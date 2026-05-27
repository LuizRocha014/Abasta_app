/// The two usage modes of Abasta.
enum UserRole {
  /// Driver/employee — sees only their own fuelings.
  collaborator('COLLABORATOR', 'Colaborador'),

  /// Manager — sees the whole team and downloads reports.
  admin('ADMIN', 'Gestor');

  const UserRole(this.apiValue, this.label);

  final String apiValue;
  final String label;

  bool get isAdmin => this == UserRole.admin;

  static UserRole fromApi(String? value) {
    final v = (value ?? '').toUpperCase();
    return UserRole.values.firstWhere(
      (r) => r.apiValue == v,
      orElse: () => UserRole.collaborator,
    );
  }
}
