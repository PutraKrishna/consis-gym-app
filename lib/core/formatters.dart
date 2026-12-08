import 'package:intl/intl.dart';

/// Indonesian number/date formatting shared by every screen.
///
/// Numbers: comma decimal, dot thousands. 1RM always has one decimal.
abstract final class Formatters {
  static final NumberFormat _decimal1 = NumberFormat('#,##0.0', 'id_ID');
  static final NumberFormat _integer = NumberFormat('#,##0', 'id_ID');

  /// `133,3` — always one decimal, used for 1RM.
  static String oneDecimal(double value) => _decimal1.format(value);

  /// `12.480` — whole kilograms for volumes.
  static String integer(double value) => _integer.format(value);

  /// Inline weight, e.g. `133,3 kg`.
  static String weight(double value) => '${oneDecimal(value)} kg';

  /// `850` kg up to `99.999`, then tons (`100 t`).
  static String volume(double totalKg) {
    if (totalKg >= 100000) {
      return '${oneDecimal(totalKg / 1000)} t';
    }
    return '${integer(totalKg)} kg';
  }

  /// `+18%` or `−4%` (true minus sign), null when there is nothing to compare.
  static String signedPercent(double? percent) {
    if (percent == null) return '—';
    final int rounded = percent.round();
    if (rounded == 0) return '0%';
    final String sign = rounded > 0 ? '+' : '−';
    return '$sign${rounded.abs()}%';
  }

  /// `Selasa, 8 Des 2026`
  static String dateLong(DateTime date) =>
      DateFormat('EEEE, d MMM yyyy', 'id_ID').format(date);

  /// `8 Des 2026`
  static String dateShort(DateTime date) =>
      DateFormat('d MMM yyyy', 'id_ID').format(date);

  /// `SELASA · 8 DES 2026`
  static String dateOverline(DateTime date) =>
      DateFormat('EEEE · d MMM yyyy', 'id_ID').format(date).toUpperCase();

  /// `2 hari lalu` under a week, otherwise the short date.
  static String relativeDate(DateTime date, {DateTime? now}) {
    final DateTime today = now ?? DateTime.now();
    final DateTime a = DateTime(date.year, date.month, date.day);
    final DateTime b = DateTime(today.year, today.month, today.day);
    final int days = b.difference(a).inDays;
    if (days <= 0) return 'Hari ini';
    if (days == 1) return 'Kemarin';
    if (days < 7) return '$days hari lalu';
    return dateShort(date);
  }

  /// `Sep` — short month label for the heatmap header.
  static String monthShort(DateTime date) =>
      DateFormat('MMM', 'id_ID').format(date);

  /// `01:30`
  static String clock(int totalSeconds) {
    final int minutes = totalSeconds ~/ 60;
    final int seconds = totalSeconds % 60;
    return '${minutes.toString().padLeft(2, '0')}:'
        '${seconds.toString().padLeft(2, '0')}';
  }
}
