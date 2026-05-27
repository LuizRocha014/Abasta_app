import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../../core/widgets/async_value_view.dart';
import '../../domain/registration_repository.dart';
import '../registration_providers.dart';

/// Lista genérica de um tipo de cadastro: editar (toque), excluir e criar.
/// Para veículos, oferece também "Definir motorista".
class CadastroListPage extends ConsumerWidget {
  const CadastroListPage({super.key, required this.type});

  final CadastroType type;

  String get _title => switch (type) {
        CadastroType.colaboradores => 'Colaboradores',
        CadastroType.veiculos => 'Veículos',
        CadastroType.postos => 'Postos',
        CadastroType.contas => 'Contas de combustível',
      };

  String get _createRoute => switch (type) {
        CadastroType.colaboradores => AppRoutes.cadastroCollaborator,
        CadastroType.veiculos => AppRoutes.cadastroVehicle,
        CadastroType.postos => AppRoutes.cadastroStation,
        CadastroType.contas => AppRoutes.cadastroFuelAccount,
      };

  bool get _canEdit => type != CadastroType.colaboradores;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(cadastroListProvider(type));

    return Scaffold(
      backgroundColor: AppColors.bg1,
      appBar: AppBar(
        title: Text(_title, style: AppType.h3),
        leading: IconButton(
          icon: const Icon(AppIcons.arrowLeft, color: AppColors.fg1),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.cadastros),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        backgroundColor: AppColors.primary,
        foregroundColor: Colors.white,
        icon: const Icon(AppIcons.plus),
        label: const Text('Novo'),
        onPressed: () async {
          await context.push(_createRoute);
          ref.invalidate(cadastroListProvider(type));
        },
      ),
      body: AsyncValueView<List<RegItem>>(
        value: items,
        onRetry: () => ref.invalidate(cadastroListProvider(type)),
        data: (list) {
          if (list.isEmpty) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.x6),
                child: Text('Nada cadastrado ainda. Toque em “Novo”.',
                    textAlign: TextAlign.center,
                    style: AppType.body.copyWith(color: AppColors.fg2)),
              ),
            );
          }
          return ListView.separated(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x9),
            itemCount: list.length,
            separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.x3),
            itemBuilder: (context, i) => _Row(
              item: list[i],
              canEdit: _canEdit,
              showAssign: type == CadastroType.veiculos,
              onEdit: () async {
                await context.push(_createRoute, extra: list[i]);
                ref.invalidate(cadastroListProvider(type));
              },
              onDelete: () => _confirmDelete(context, ref, list[i]),
              onAssign: () => _assignDriver(context, ref, list[i]),
            ),
          );
        },
      ),
    );
  }

  Future<void> _confirmDelete(BuildContext context, WidgetRef ref, RegItem item) async {
    final ok = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Remover?'),
        content: Text('Remover "${item.title}"? Isso desativa o registro.'),
        actions: [
          TextButton(onPressed: () => Navigator.pop(ctx, false), child: const Text('Cancelar')),
          TextButton(onPressed: () => Navigator.pop(ctx, true), child: const Text('Remover')),
        ],
      ),
    );
    if (ok != true) return;

    final repo = ref.read(registrationRepositoryProvider);
    final result = await switch (type) {
      CadastroType.colaboradores => repo.deleteCollaborator(item.id),
      CadastroType.veiculos => repo.deleteVehicle(item.id),
      CadastroType.postos => repo.deleteStation(item.id),
      CadastroType.contas => repo.deleteFuelAccount(item.id),
    };
    if (!context.mounted) return;
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message))),
      (_) {
        ref.invalidate(cadastroListProvider(type));
        ScaffoldMessenger.of(context).showSnackBar(const SnackBar(content: Text('Removido.')));
      },
    );
  }

  Future<void> _assignDriver(BuildContext context, WidgetRef ref, RegItem vehicle) async {
    final repo = ref.read(registrationRepositoryProvider);
    final collabsResult = await repo.listCollaborators();
    if (!context.mounted) return;
    final collaborators = collabsResult.fold((_) => <RegItem>[], (l) => l);
    if (collaborators.isEmpty) {
      ScaffoldMessenger.of(context)
          .showSnackBar(const SnackBar(content: Text('Cadastre um colaborador primeiro.')));
      return;
    }

    final chosen = await showModalBottomSheet<RegItem>(
      context: context,
      backgroundColor: AppColors.surface,
      builder: (ctx) => SafeArea(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Padding(
              padding: const EdgeInsets.all(AppSpacing.x4),
              child: Text('Motorista de ${vehicle.title}', style: AppType.h3),
            ),
            for (final c in collaborators)
              ListTile(
                title: Text(c.title),
                subtitle: c.subtitle == null ? null : Text(c.subtitle!),
                onTap: () => Navigator.pop(ctx, c),
              ),
          ],
        ),
      ),
    );
    if (chosen == null || !context.mounted) return;

    final result = await repo.assignDriver(vehicleId: vehicle.id, userId: chosen.id);
    if (!context.mounted) return;
    result.fold(
      (f) => ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(f.message))),
      (_) => ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('${chosen.title} agora dirige ${vehicle.title}.'))),
    );
  }
}

class _Row extends StatelessWidget {
  const _Row({
    required this.item,
    required this.canEdit,
    required this.showAssign,
    required this.onEdit,
    required this.onDelete,
    required this.onAssign,
  });

  final RegItem item;
  final bool canEdit;
  final bool showAssign;
  final VoidCallback onEdit;
  final VoidCallback onDelete;
  final VoidCallback onAssign;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      onTap: canEdit ? onEdit : null,
      padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.x4, vertical: AppSpacing.x3),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(item.title, style: AppType.bodyStrong),
                if (item.subtitle != null && item.subtitle!.isNotEmpty)
                  Text(item.subtitle!,
                      style: AppType.small.copyWith(color: AppColors.fg2),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis),
              ],
            ),
          ),
          if (showAssign)
            IconButton(
              tooltip: 'Definir motorista',
              icon: const Icon(AppIcons.user, size: 20, color: AppColors.fg2),
              onPressed: onAssign,
            ),
          IconButton(
            tooltip: 'Remover',
            icon: const Icon(AppIcons.alertCircle, size: 20, color: AppColors.danger),
            onPressed: onDelete,
          ),
        ],
      ),
    );
  }
}
