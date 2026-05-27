import 'package:equatable/equatable.dart';

import 'user_role.dart';

/// The authenticated person and their mode.
class AppUser extends Equatable {
  const AppUser({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.vehicle,
  });

  final String id;
  final String name;
  final String email;
  final UserRole role;
  final String? vehicle;

  /// Friendly job title shown under the name ("Motorista", "Gestora de frota").
  String get jobTitle => role.isAdmin ? 'Gestora de frota' : 'Motorista';

  String get firstName => name.split(' ').first;

  @override
  List<Object?> get props => [id, name, email, role, vehicle];
}
