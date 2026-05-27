import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_icons.dart';
import '../../../../core/theme/app_radius_ext.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../auth/presentation/controllers/session_controller.dart';
import '../registration_providers.dart';

/// Hub de cadastros do gestor: ponto de entrada para criar colaborador,
/// veículo, posto, conta de combustível, convite e editar a empresa.
class CadastrosHubPage extends ConsumerWidget {
  const CadastrosHubPage({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final isAdmin = ref.watch(sessionControllerProvider)?.role.isAdmin ?? false;

    return Scaffold(
      backgroundColor: AppColors.bg1,
      appBar: AppBar(
        title: Text('Cadastros', style: AppType.h3),
        leading: IconButton(
          icon: const Icon(AppIcons.arrowLeft, color: AppColors.fg1),
          onPressed: () =>
              context.canPop() ? context.pop() : context.go(AppRoutes.settings),
        ),
      ),
      body: !isAdmin
          ? Center(
              child: Padding(
                padding: const EdgeInsets.all(AppSpacing.x6),
                child: Text(
                  'Apenas gestores podem fazer cadastros.',
                  textAlign: TextAlign.center,
                  style: AppType.body.copyWith(color: AppColors.fg2),
                ),
              ),
            )
          : ListView(
              padding: const EdgeInsets.fromLTRB(
                  AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
              children: [
                Text('O que você quer cadastrar?', style: AppType.h2),
                const SizedBox(height: AppSpacing.x1),
                Text(
                  'Tudo que sua frota precisa para registrar abastecimentos.',
                  style: AppType.body.copyWith(color: AppColors.fg2),
                ),
                const SizedBox(height: AppSpacing.x5),
                _Tile(
                  icon: AppIcons.user,
                  bg: AppColors.primary25,
                  fg: AppColors.primaryPress,
                  title: 'Colaboradores',
                  subtitle: 'Motoristas e gestores da equipe',
                  onTap: () => context.push(
                      AppRoutes.cadastroListPath(CadastroType.colaboradores.name)),
                ),
                _Tile(
                  icon: AppIcons.fuel,
                  bg: AppColors.success25,
                  fg: AppColors.success,
                  title: 'Veículos',
                  subtitle: 'Frota e vínculo com motoristas',
                  onTap: () => context
                      .push(AppRoutes.cadastroListPath(CadastroType.veiculos.name)),
                ),
                _Tile(
                  icon: AppIcons.mapPin,
                  bg: AppColors.info25,
                  fg: AppColors.info,
                  title: 'Postos',
                  subtitle: 'Postos onde a equipe abastece',
                  onTap: () => context
                      .push(AppRoutes.cadastroListPath(CadastroType.postos.name)),
                ),
                _Tile(
                  icon: AppIcons.banknote,
                  bg: AppColors.accent50,
                  fg: const Color(0xFF854D0E),
                  title: 'Contas de combustível',
                  subtitle: 'Contas da empresa nas distribuidoras',
                  onTap: () => context
                      .push(AppRoutes.cadastroListPath(CadastroType.contas.name)),
                ),
                _Tile(
                  icon: AppIcons.mail,
                  bg: AppColors.primary25,
                  fg: AppColors.primaryPress,
                  title: 'Convite',
                  subtitle: 'Convide alguém por e-mail',
                  onTap: () => context.push(AppRoutes.cadastroInvitation),
                ),
                _Tile(
                  icon: AppIcons.briefcase,
                  bg: AppColors.slate100,
                  fg: AppColors.slate700,
                  title: 'Empresa',
                  subtitle: 'Dados e orçamento da empresa',
                  onTap: () => context.push(AppRoutes.cadastroCompany),
                ),
              ],
            ),
    );
  }
}

class _Tile extends StatelessWidget {
  const _Tile({
    required this.icon,
    required this.bg,
    required this.fg,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  final IconData icon;
  final Color bg;
  final Color fg;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: AppSpacing.x3),
      child: AbastaCard(
        onTap: onTap,
        padding: const EdgeInsets.all(AppSpacing.x4),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              decoration: BoxDecoration(color: bg, borderRadius: AppRadii.md),
              child: Icon(icon, size: 22, color: fg),
            ),
            const SizedBox(width: AppSpacing.x4),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: AppType.bodyStrong),
                  Text(subtitle,
                      style: AppType.small.copyWith(color: AppColors.fg2)),
                ],
              ),
            ),
            const Icon(AppIcons.chevronRight, size: 18, color: AppColors.fg3),
          ],
        ),
      ),
    );
  }
}
