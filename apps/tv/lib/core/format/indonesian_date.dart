/// Indonesian (id-ID) date and time formatting.
///
/// Intl is deliberately not added: the app needs three fixed formats and the
/// Hijri calendar is still undecided (open item P-10), so a package would add
/// weight without answering the open question.
library;

const List<String> _weekdayNames = <String>[
  'Senin',
  'Selasa',
  'Rabu',
  'Kamis',
  'Jumat',
  'Sabtu',
  'Minggu',
];

const List<String> _monthNames = <String>[
  'Januari',
  'Februari',
  'Maret',
  'April',
  'Mei',
  'Juni',
  'Juli',
  'Agustus',
  'September',
  'Oktober',
  'November',
  'Desember',
];

String _twoDigits(int value) => value.toString().padLeft(2, '0');

/// `Kamis` — [DateTime.weekday] is 1 (Monday) through 7 (Sunday).
String formatWeekdayId(DateTime date) => _weekdayNames[date.weekday - 1];

/// `3 Desember 2026`.
String formatDateId(DateTime date) =>
    '${date.day} ${_monthNames[date.month - 1]} ${date.year}';

/// `Kamis, 3 Desember 2026`.
String formatLongDateId(DateTime date) =>
    '${formatWeekdayId(date)}, ${formatDateId(date)}';

/// `13:15` — 24-hour clock, tabular-friendly.
String formatClockId(DateTime date) =>
    '${_twoDigits(date.hour)}:${_twoDigits(date.minute)}';

/// `42`.
String formatSecondsId(DateTime date) => _twoDigits(date.second);
