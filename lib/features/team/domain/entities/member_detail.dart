import 'package:equatable/equatable.dart';

import '../../../fueling/domain/entities/fuel_entry.dart';
import 'team_member.dart';

/// A member plus their fueling history — the manager's drill-in payload.
///
/// Reuses [FuelEntry] from the fueling feature as the shared entry model rather
/// than duplicating it.
class MemberDetail extends Equatable {
  const MemberDetail({required this.member, required this.entries});

  final TeamMember member;
  final List<FuelEntry> entries;

  @override
  List<Object?> get props => [member, entries];
}
