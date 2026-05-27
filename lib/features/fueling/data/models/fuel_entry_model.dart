import '../../../../core/domain/fuel_type.dart';
import '../../../../core/utils/entry_label.dart';
import '../../domain/entities/fuel_entry.dart';

class FuelEntryModel {
  const FuelEntryModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.station,
    required this.fuel,
    required this.liters,
    required this.pricePerLiter,
    required this.total,
    required this.km,
    required this.whenLabel,
    required this.dateLabel,
  });

  final String id;
  final String userId;
  final String userName;
  final String station;
  final String fuel;
  final double liters;
  final double pricePerLiter;
  final double total;
  final int km;
  final String whenLabel;
  final String dateLabel;

  factory FuelEntryModel.fromJson(Map<String, dynamic> json) => FuelEntryModel(
        id: json['id'] as String,
        userId: json['userId'] as String? ?? '',
        userName: json['userName'] as String? ?? '',
        station: json['station'] as String,
        fuel: json['fuel'] as String,
        liters: (json['liters'] as num).toDouble(),
        pricePerLiter: (json['pricePerLiter'] as num?)?.toDouble() ?? 0,
        total: (json['total'] as num).toDouble(),
        km: (json['km'] as num?)?.toInt() ?? 0,
        whenLabel: json['when'] as String? ?? '',
        dateLabel: json['date'] as String? ?? '',
      );

  /// Constrói a partir do JSON da API (`FuelEntryDto`), resolvendo o código do
  /// combustível (por id) e o nome do colaborador (por id) com os catálogos.
  factory FuelEntryModel.fromApi(
    Map<String, dynamic> json, {
    required Map<int, String> fuelCodeById,
    required Map<String, String> userNameById,
  }) {
    final fueledAt = EntryLabel.parse(json['fueledAt'] as String);
    final userId = json['userId'] as String? ?? '';
    final fuelTypeId = (json['fuelTypeId'] as num?)?.toInt() ?? 0;
    return FuelEntryModel(
      id: json['id'] as String,
      userId: userId,
      userName: userNameById[userId] ?? '',
      station: (json['stationName'] as String?) ?? '',
      fuel: fuelCodeById[fuelTypeId] ?? FuelType.gasolina.apiValue,
      liters: (json['liters'] as num).toDouble(),
      pricePerLiter: (json['pricePerLiter'] as num?)?.toDouble() ?? 0,
      total: (json['totalAmount'] as num).toDouble(),
      km: (json['odometerKm'] as num?)?.toInt() ?? 0,
      whenLabel: EntryLabel.relativeLabel(fueledAt),
      dateLabel: EntryLabel.dateLabel(fueledAt),
    );
  }

  FuelEntry toEntity() => FuelEntry(
        id: id,
        userId: userId,
        userName: userName,
        station: station,
        fuel: FuelType.fromApi(fuel),
        liters: liters,
        pricePerLiter: pricePerLiter,
        total: total,
        km: km,
        whenLabel: whenLabel,
        dateLabel: dateLabel,
      );
}
