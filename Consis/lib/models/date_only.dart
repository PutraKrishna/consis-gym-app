/// Date helpers shared by models. Pure Dart, no Flutter, no intl.
library;

/// Formats a date as the database's `yyyy-MM-dd`.
String formatDateOnly(DateTime date) {
  final String month = date.month.toString().padLeft(2, '0');
  final String day = date.day.toString().padLeft(2, '0');
  return '${date.year.toString().padLeft(4, '0')}-$month-$day';
}

/// Parses a `yyyy-MM-dd` string into a local date at midnight.
DateTime parseDateOnly(String value) {
  final List<String> parts = value.split('-');
  if (parts.length != 3) {
    throw FormatException('Tanggal tidak valid', value);
  }
  return DateTime(
    int.parse(parts[0]),
    int.parse(parts[1]),
    int.parse(parts[2]),
  );
}

/// Drops the time component.
DateTime dateOnly(DateTime value) =>
    DateTime(value.year, value.month, value.day);

/// Formats a timestamp as ISO-8601 for `created_at` columns.
String formatTimestamp(DateTime value) => value.toIso8601String();

/// Parses an ISO-8601 timestamp.
DateTime parseTimestamp(String value) => DateTime.parse(value);
