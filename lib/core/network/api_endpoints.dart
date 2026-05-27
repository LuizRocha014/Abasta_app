/// REST paths of the Abasta API (`Abasta.Api`). All under `/api`.
abstract final class ApiEndpoints {
  // Auth
  static const String login = '/api/auth/login';
  static const String signup = '/api/auth/signup';
  static const String refresh = '/api/auth/refresh';
  static const String logout = '/api/auth/logout';
  static const String verifyEmail = '/api/auth/verify-email';
  static const String resendCode = '/api/auth/resend-code';

  // Users (escopo = empresa do token)
  static const String users = '/api/users';
  static const String me = '/api/users/me';
  static String user(String id) => '/api/users/$id';

  // Fuel entries
  static const String fuelEntries = '/api/fuel-entries';
  static String fuelEntry(String id) => '/api/fuel-entries/$id';

  // Catálogos / frota
  static const String fuelTypes = '/api/fuel-types';
  static const String vehicles = '/api/vehicles';

  // Cadastros (gestor)
  static const String stations = '/api/stations';
  static const String fuelAccounts = '/api/fuel-accounts';
  static const String company = '/api/company';

  // Agregações (painéis)
  static const String team = '/api/team';
  static const String teamOverview = '/api/team/overview';
  static const String reports = '/api/reports';
  static const String meDashboard = '/api/me/dashboard';
  static const String myVehicle = '/api/vehicles/mine';
  static String assignDriver(String vehicleId) =>
      '/api/vehicles/$vehicleId/assign';

  // Acessos
  static const String invitations = '/api/invitations';
  static const String accessLogs = '/api/access-logs';
}
