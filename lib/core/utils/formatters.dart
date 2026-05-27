import 'package:intl/intl.dart';

/// Brazilian formatting helpers — money always `R$ 1.234,56`, decimal comma,
/// litres `38,5 L`, odometer `48.230 km` (lowercase unit).
abstract final class Fmt {
  static final NumberFormat _brl = NumberFormat.currency(
    locale: 'pt_BR',
    symbol: r'R$',
    decimalDigits: 2,
  );
  static final NumberFormat _decimal1 =
      NumberFormat('#,##0.0', 'pt_BR');
  static final NumberFormat _decimal2 =
      NumberFormat('#,##0.00', 'pt_BR');
  static final NumberFormat _integer = NumberFormat('#,##0', 'pt_BR');

  /// `R$ 1.847,30`
  static String money(num value) => _brl.format(value);

  /// Money without the trailing `,00` cents when whole (for chart labels).
  static String moneyCompact(num value) {
    final formatted = money(value);
    return formatted.endsWith(',00')
        ? formatted.substring(0, formatted.length - 3)
        : formatted;
  }

  /// `38,5 L`
  static String liters(num value) => '${_decimal1.format(value)} L';

  /// `48.230 km`
  static String km(num value) => '${_integer.format(value)} km';

  /// `5,89` — price per litre, two decimals, no symbol.
  static String pricePerLiter(num value) => _decimal2.format(value);

  /// `R$/L` average shown on detail cards.
  static String kmPerLiter(num value) => '${_decimal1.format(value)} km/L';
}
