import '../../domain/entities/app_user.dart';
import '../../domain/entities/user_role.dart';

/// Data Transfer Object: knows how to (de)serialise JSON and convert to the
/// domain [AppUser]. The domain entity stays free of JSON concerns.
class AppUserModel {
  const AppUserModel({
    required this.id,
    required this.name,
    required this.email,
    required this.role,
    this.vehicle,
  });

  final String id;
  final String name;
  final String email;
  final String role;
  final String? vehicle;

  factory AppUserModel.fromJson(Map<String, dynamic> json) => AppUserModel(
        id: json['id'] as String,
        name: json['name'] as String,
        email: json['email'] as String,
        role: json['role'] as String? ?? UserRole.collaborator.apiValue,
        vehicle: json['vehicle'] as String?,
      );

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'email': email,
        'role': role,
        'vehicle': vehicle,
      };

  AppUser toEntity() => AppUser(
        id: id,
        name: name,
        email: email,
        role: UserRole.fromApi(role),
        vehicle: vehicle,
      );
}
