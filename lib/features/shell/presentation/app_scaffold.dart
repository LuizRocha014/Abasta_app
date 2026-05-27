import 'package:flutter/material.dart';
import 'package:abasta/core/theme/app_icons.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../../core/router/app_routes.dart';
import '../../../core/theme/app_colors.dart';
import '../../../core/theme/app_typography.dart';
import '../../auth/presentation/controllers/session_controller.dart';

/// App shell: hosts the routed page and the role-aware bottom tab bar.
class AppScaffold extends ConsumerWidget {
  const AppScaffold({super.key, required this.location, required this.child});

  final String location;
  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final user = ref.watch(sessionControllerProvider);
    final isAdmin = user?.role.isAdmin ?? false;

    final tabs = isAdmin ? _adminTabs : _collaboratorTabs;

    return Scaffold(
      backgroundColor: AppColors.bg1,
      body: child,
      bottomNavigationBar: _BottomTabs(tabs: tabs, location: location),
    );
  }

  static const _collaboratorTabs = [
    _Tab(AppRoutes.dashboard, 'Início', AppIcons.home, AppIcons.home),
    _Tab(AppRoutes.history, 'Histórico', AppIcons.receipt,
        AppIcons.receipt),
    _Tab(AppRoutes.newReceipt, '', AppIcons.plus, AppIcons.plus, primary: true),
    _Tab(AppRoutes.reports, 'Relatórios', AppIcons.chart,
        AppIcons.chart),
    _Tab(AppRoutes.settings, 'Perfil', AppIcons.user, AppIcons.user),
  ];

  static const _adminTabs = [
    _Tab(AppRoutes.team, 'Equipe', AppIcons.users, AppIcons.users),
    _Tab(AppRoutes.reports, 'Relatórios', AppIcons.chart,
        AppIcons.chart),
    _Tab(AppRoutes.history, 'Histórico', AppIcons.receipt,
        AppIcons.receipt),
    _Tab(AppRoutes.settings, 'Perfil', AppIcons.user, AppIcons.user),
  ];
}

class _Tab {
  const _Tab(this.route, this.label, this.icon, this.activeIcon,
      {this.primary = false});
  final String route;
  final String label;
  final IconData icon;
  final IconData activeIcon;
  final bool primary;
}

class _BottomTabs extends StatelessWidget {
  const _BottomTabs({required this.tabs, required this.location});

  final List<_Tab> tabs;
  final String location;

  @override
  Widget build(BuildContext context) {
    return Container(
      decoration: const BoxDecoration(
        color: AppColors.surface,
        border: Border(top: BorderSide(color: AppColors.border1)),
      ),
      child: SafeArea(
        top: false,
        child: SizedBox(
          height: 64,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: tabs.map((t) => _buildTab(context, t)).toList(),
          ),
        ),
      ),
    );
  }

  Widget _buildTab(BuildContext context, _Tab tab) {
    final selected = location == tab.route ||
        (location.startsWith(tab.route) && tab.route != '/');

    void onTap() {
      // The "Registrar" tab opens a full-screen flow on top of the shell.
      if (tab.route == AppRoutes.newReceipt) {
        context.push(AppRoutes.newReceipt);
      } else {
        context.go(tab.route);
      }
    }

    if (tab.primary) {
      return Expanded(
        child: Center(
          child: GestureDetector(
            onTap: onTap,
            child: Container(
              width: 52,
              height: 52,
              decoration: BoxDecoration(
                color: AppColors.primary,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: AppColors.primary.withValues(alpha: 0.35),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ],
              ),
              child: const Icon(AppIcons.plus, size: 28, color: Colors.white),
            ),
          ),
        ),
      );
    }

    final color = selected ? AppColors.primary : AppColors.fg3;
    return Expanded(
      child: InkWell(
        onTap: onTap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(selected ? tab.activeIcon : tab.icon, size: 22, color: color),
            const SizedBox(height: 3),
            Text(tab.label,
                style: AppType.caption
                    .copyWith(color: color, fontWeight: FontWeight.w600)),
          ],
        ),
      ),
    );
  }
}
