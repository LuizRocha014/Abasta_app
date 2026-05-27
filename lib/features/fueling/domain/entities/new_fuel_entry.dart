import '../../../../core/domain/fuel_type.dart';

/// Draft a collaborator submits when registering a fueling. The backend assigns
/// the id, user and timestamps.
class NewFuelEntry {
  const NewFuelEntry({
    required this.station,
    required this.fuel,
    required this.liters,
    required this.pricePerLiter,
    required this.total,
    this.km,
  });

  final String station;
  final FuelType fuel;
  final double liters;
  final double pricePerLiter;
  final double total;
  final int? km;

  Map<String, dynamic> toJson() => {
        'station': station,
        'fuel': fuel.apiValue,
        'liters': liters,
        'pricePerLiter': pricePerLiter,
        'total': total,
        'km': km,
      };
}
