/// Data-layer exceptions thrown by datasources and caught by repository
/// implementations, which map them to [Failure]s.
class ServerException implements Exception {
  ServerException(this.message, {this.statusCode});

  final String message;
  final int? statusCode;
}

class NetworkException implements Exception {
  NetworkException([this.message = 'Sem conexão.']);

  final String message;
}

class AuthException implements Exception {
  AuthException([this.message = 'Credenciais inválidas.']);

  final String message;
}
