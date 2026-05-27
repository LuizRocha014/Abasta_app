/// Formata datas de abastecimento vindas da API (ISO UTC) para os rótulos que
/// o app exibe — usado pelos datasources remotos ao montar os modelos.
abstract final class EntryLabel {
  static const _months = [
    'jan', 'fev', 'mar', 'abr', 'mai', 'jun',
    'jul', 'ago', 'set', 'out', 'nov', 'dez',
  ];

  static DateTime parse(String iso) => DateTime.parse(iso).toLocal();

  static String monthAbbr(DateTime dt) => _months[dt.month - 1];

  /// "25 mai · 14:32"
  static String dateLabel(DateTime dt) {
    final hh = dt.hour.toString().padLeft(2, '0');
    final mm = dt.minute.toString().padLeft(2, '0');
    return '${dt.day} ${monthAbbr(dt)} · $hh:$mm';
  }

  /// "agora há pouco" / "há 3 horas" / "ontem · 17:08" / "20 mai"
  static String relativeLabel(DateTime dt) {
    final now = DateTime.now();
    final diff = now.difference(dt);
    if (diff.inMinutes < 60) return 'agora há pouco';
    if (diff.inHours < 24 && now.day == dt.day) {
      return 'há ${diff.inHours} ${diff.inHours == 1 ? 'hora' : 'horas'}';
    }
    final yesterday = now.subtract(const Duration(days: 1));
    if (dt.year == yesterday.year && dt.month == yesterday.month && dt.day == yesterday.day) {
      final hh = dt.hour.toString().padLeft(2, '0');
      final mm = dt.minute.toString().padLeft(2, '0');
      return 'ontem · $hh:$mm';
    }
    return '${dt.day} ${monthAbbr(dt)}';
  }
}
