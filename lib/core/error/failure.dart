import 'package:equatable/equatable.dart';

/// Domain-level error. Repositories translate exceptions into [Failure]s so the
/// presentation layer never touches raw network/parse errors.
sealed class Failure extends Equatable {
  const Failure(this.message);

  final String message;

  @override
  List<Object?> get props => [message];
}

/// The request reached the server but it answered with an error status.
class ServerFailure extends Failure {
  const ServerFailure(super.message, {this.statusCode});

  final int? statusCode;

  @override
  List<Object?> get props => [message, statusCode];
}

/// No connectivity / timeout / DNS — the request never got an answer.
class NetworkFailure extends Failure {
  const NetworkFailure([super.message = 'Sem conexão. Tente de novo.']);
}

/// Credentials rejected or session expired.
class AuthFailure extends Failure {
  const AuthFailure([super.message = 'E-mail ou senha não conferem.']);
}

/// Anything we did not anticipate.
class UnexpectedFailure extends Failure {
  const UnexpectedFailure([super.message = 'Algo deu errado. Tente de novo.']);
}
