import '../../domain/entities/team_member.dart';

class TeamMemberModel {
  const TeamMemberModel({
    required this.id,
    required this.name,
    required this.role,
    required this.vehicle,
    required this.email,
    required this.total,
    required this.liters,
    required this.entries,
    required this.deltaPct,
  });

  final String id;
  final String name;
  final String role;
  final String vehicle;
  final String email;
  final double total;
  final double liters;
  final int entries;
  final int deltaPct;

  factory TeamMemberModel.fromJson(Map<String, dynamic> json) =>
      TeamMemberModel(
        id: json['id'] as String,
        name: json['name'] as String,
        role: json['role'] as String,
        vehicle: json['vehicle'] as String? ?? '',
        email: json['email'] as String? ?? '',
        total: (json['total'] as num).toDouble(),
        liters: (json['liters'] as num).toDouble(),
        entries: (json['entries'] as num).toInt(),
        deltaPct: (json['delta'] as num).toInt(),
      );

  TeamMember toEntity() => TeamMember(
        id: id,
        name: name,
        role: role,
        vehicle: vehicle,
        email: email,
        total: total,
        liters: liters,
        entries: entries,
        deltaPct: deltaPct,
      );
}
