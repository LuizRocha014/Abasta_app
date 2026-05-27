import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/app_routes.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../core/theme/app_spacing.dart';
import '../../../../core/theme/app_typography.dart';
import '../../../../core/widgets/abasta_avatar.dart';
import '../../../../core/widgets/abasta_badge.dart';
import '../../../../core/widgets/abasta_button.dart';
import '../../../../core/widgets/abasta_card.dart';
import '../../../auth/presentation/controllers/session_controller.dart';
import '../widgets/settings_row.dart';
import '../widgets/toggle_row.dart';

class SettingsPage extends ConsumerStatefulWidget {
  const SettingsPage({super.key});

  @override
  ConsumerState<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends ConsumerState<SettingsPage> {
  // Local notification preferences. Wire to `ApiEndpoints.notificationPrefs`
  // via a settings repository when the backend exists.
  bool _newReceipt = true;
  bool _weeklyReport = true;
  bool _overBudget = true;

  @override
  Widget build(BuildContext context) {
    final user = ref.watch(sessionControllerProvider);
    if (user == null) return const SizedBox.shrink();
    final isAdmin = user.role.isAdmin;

    return SafeArea(
      bottom: false,
      child: ListView(
        padding: const EdgeInsets.fromLTRB(
            AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x6),
        children: [
          Text('Perfil', style: AppType.h1),
          const SizedBox(height: 4),
          Text('Suas informações e preferências do app.',
              style: AppType.body.copyWith(color: AppColors.fg2)),
          const SizedBox(height: AppSpacing.x5),

          // Profile card
          AbastaCard(
            child: Row(
              children: [
                AbastaAvatar(name: user.name, size: 60),
                const SizedBox(width: AppSpacing.x4),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(user.name, style: AppType.h3),
                      Text(user.email,
                          style: AppType.small.copyWith(color: AppColors.fg2),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis),
                      const SizedBox(height: 6),
                      Wrap(
                        spacing: 8,
                        children: [
                          AbastaBadge(
                            label: isAdmin ? 'Gestor' : 'Colaborador',
                            variant: isAdmin
                                ? AbastaBadgeVariant.info
                                : AbastaBadgeVariant.orange,
                          ),
                          if (user.vehicle != null)
                            AbastaBadge(label: user.vehicle!),
                        ],
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: AppSpacing.x4),

          // Cadastros (somente gestor)
          if (isAdmin) ...[
            _SectionCard(
              title: 'Gestão',
              children: [
                SettingsRow(
                  icon: AppIcons.plus,
                  title: 'Cadastros',
                  subtitle: 'Colaboradores, veículos, postos, empresa…',
                  onTap: () => context.push(AppRoutes.cadastros),
                ),
              ],
            ),
            const SizedBox(height: AppSpacing.x4),
          ],

          // Account
          _SectionCard(
            title: 'Conta',
            children: [
              SettingsRow(
                icon: AppIcons.mail,
                title: 'E-mail',
                subtitle: user.email,
              ),
              const Divider(height: 1),
              const SettingsRow(
                icon: AppIcons.lock,
                title: 'Trocar senha',
                subtitle: 'Última troca há 3 meses',
              ),
              const Divider(height: 1),
              SettingsRow(
                icon: AppIcons.car,
                title: 'Veículo',
                subtitle: user.vehicle ?? 'Não informado',
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x4),

          // Notifications
          _SectionCard(
            title: 'Notificações',
            children: [
              ToggleRow(
                icon: AppIcons.receipt,
                title: 'Confirmar abastecimento',
                subtitle: 'Avisa quando o cupom for lido',
                value: _newReceipt,
                onChanged: (v) => setState(() => _newReceipt = v),
              ),
              const Divider(height: 1),
              ToggleRow(
                icon: AppIcons.chart,
                title: 'Resumo semanal',
                subtitle: 'Toda segunda às 8h',
                value: _weeklyReport,
                onChanged: (v) => setState(() => _weeklyReport = v),
              ),
              const Divider(height: 1),
              ToggleRow(
                icon: AppIcons.alertCircle,
                title: 'Avisar se passar do limite',
                subtitle: 'Quando seu gasto chegar a 80% do orçamento',
                value: _overBudget,
                onChanged: (v) => setState(() => _overBudget = v),
              ),
            ],
          ),
          const SizedBox(height: AppSpacing.x4),

          // Logout
          AbastaCard(
            borderColor: AppColors.danger100,
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Sair da conta',
                          style: AppType.bodyStrong
                              .copyWith(color: AppColors.danger)),
                      Text('Você precisará entrar de novo na próxima vez.',
                          style:
                              AppType.small.copyWith(color: AppColors.fg2)),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.x3),
                AbastaButton(
                  label: 'Sair',
                  variant: AbastaButtonVariant.secondary,
                  icon: AppIcons.logout,
                  onPressed: () =>
                      ref.read(sessionControllerProvider.notifier).signOut(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _SectionCard extends StatelessWidget {
  const _SectionCard({required this.title, required this.children});
  final String title;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    return AbastaCard(
      padding: EdgeInsets.zero,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(
                AppSpacing.x5, AppSpacing.x4, AppSpacing.x5, AppSpacing.x2),
            child: Text(title.toUpperCase(),
                style: AppType.caption.copyWith(
                    color: AppColors.fg3,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.6)),
          ),
          ...children,
        ],
      ),
    );
  }
}
