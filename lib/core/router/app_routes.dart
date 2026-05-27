/// Centralised route paths. Imported by pages so navigation calls stay typo-safe.
abstract final class AppRoutes {
  static const login = '/login';

  // Collaborator
  static const dashboard = '/dashboard';
  static const newReceipt = '/new';

  // Shared (role decides the content)
  static const history = '/history';
  static const reports = '/reports';
  static const settings = '/settings';

  // Admin
  static const team = '/team';
  static const memberDetail = '/team/member'; // + /:id

  static String memberDetailPath(String id) => '$memberDetail/$id';

  // Cadastros (gestor)
  static const cadastros = '/cadastros';
  static const cadastroList = '/cadastros/lista'; // + /:tipo
  static String cadastroListPath(String tipo) => '$cadastroList/$tipo';
  static const cadastroCollaborator = '/cadastros/colaborador';
  static const cadastroVehicle = '/cadastros/veiculo';
  static const cadastroStation = '/cadastros/posto';
  static const cadastroFuelAccount = '/cadastros/conta';
  static const cadastroInvitation = '/cadastros/convite';
  static const cadastroCompany = '/cadastros/empresa';
}
