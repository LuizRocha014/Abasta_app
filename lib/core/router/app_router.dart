import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/controllers/session_controller.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/fueling/presentation/pages/dashboard_page.dart';
import '../../features/fueling/presentation/pages/history_page.dart';
import '../../features/fueling/presentation/pages/new_receipt_page.dart';
import '../../features/registration/domain/registration_repository.dart';
import '../../features/registration/presentation/pages/cadastro_form_pages.dart';
import '../../features/registration/presentation/pages/cadastro_list_page.dart';
import '../../features/registration/presentation/pages/cadastros_hub_page.dart';
import '../../features/registration/presentation/registration_providers.dart';
import '../../features/reports/presentation/pages/reports_page.dart';
import '../../features/settings/presentation/pages/settings_page.dart';
import '../../features/shell/presentation/app_scaffold.dart';
import '../../features/team/presentation/pages/admin_dashboard_page.dart';
import '../../features/team/presentation/pages/user_detail_page.dart';
import 'app_routes.dart';

final _rootKey = GlobalKey<NavigatorState>();
final _shellKey = GlobalKey<NavigatorState>();

/// The app's [GoRouter]. Redirects based on the session and rebuilds when it
/// changes (sign-in / sign-out), so navigation follows auth automatically.
final routerProvider = Provider<GoRouter>((ref) {
  final refresh = ValueNotifier<int>(0);
  ref.onDispose(refresh.dispose);
  ref.listen(sessionControllerProvider, (_, _) => refresh.value++);

  return GoRouter(
    navigatorKey: _rootKey,
    initialLocation: AppRoutes.login,
    refreshListenable: refresh,
    redirect: (context, state) {
      final user = ref.read(sessionControllerProvider);
      final loggedIn = user != null;
      final atLogin = state.matchedLocation == AppRoutes.login;

      if (!loggedIn) return atLogin ? null : AppRoutes.login;
      if (atLogin) {
        return user.role.isAdmin ? AppRoutes.team : AppRoutes.dashboard;
      }
      return null;
    },
    routes: [
      GoRoute(
        path: AppRoutes.login,
        builder: (_, _) => const LoginPage(),
      ),

      // Full-screen flows pushed over the shell.
      GoRoute(
        path: AppRoutes.newReceipt,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const NewReceiptPage(),
      ),
      GoRoute(
        path: '${AppRoutes.memberDetail}/:id',
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            UserDetailPage(memberId: state.pathParameters['id']!),
      ),

      // Cadastros do gestor (full-screen).
      GoRoute(
        path: AppRoutes.cadastros,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const CadastrosHubPage(),
      ),
      GoRoute(
        path: '${AppRoutes.cadastroList}/:tipo',
        parentNavigatorKey: _rootKey,
        builder: (_, state) => CadastroListPage(
          type: CadastroType.values.byName(state.pathParameters['tipo']!),
        ),
      ),
      GoRoute(
        path: AppRoutes.cadastroCollaborator,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const CollaboratorFormPage(),
      ),
      GoRoute(
        path: AppRoutes.cadastroVehicle,
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            VehicleFormPage(initial: state.extra as RegItem?),
      ),
      GoRoute(
        path: AppRoutes.cadastroStation,
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            StationFormPage(initial: state.extra as RegItem?),
      ),
      GoRoute(
        path: AppRoutes.cadastroFuelAccount,
        parentNavigatorKey: _rootKey,
        builder: (_, state) =>
            FuelAccountFormPage(initial: state.extra as RegItem?),
      ),
      GoRoute(
        path: AppRoutes.cadastroInvitation,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const InvitationFormPage(),
      ),
      GoRoute(
        path: AppRoutes.cadastroCompany,
        parentNavigatorKey: _rootKey,
        builder: (_, _) => const CompanyFormPage(),
      ),

      // Tabbed shell.
      ShellRoute(
        navigatorKey: _shellKey,
        builder: (context, state, child) =>
            AppScaffold(location: state.matchedLocation, child: child),
        routes: [
          GoRoute(
            path: AppRoutes.dashboard,
            builder: (_, _) => const DashboardPage(),
          ),
          GoRoute(
            path: AppRoutes.history,
            builder: (_, _) => const HistoryPage(),
          ),
          GoRoute(
            path: AppRoutes.reports,
            builder: (_, _) => const ReportsPage(),
          ),
          GoRoute(
            path: AppRoutes.settings,
            builder: (_, _) => const SettingsPage(),
          ),
          GoRoute(
            path: AppRoutes.team,
            builder: (_, _) => const AdminDashboardPage(),
          ),
        ],
      ),
    ],
  );
});
