/// Hijri (Umm al-Qura) conversion and Indonesian formatting for ELFAN TV.
///
/// ## Source
///
/// The month starts come from the Umm al-Qura table shipped with the `hijri`
/// package (pub.dev 3.0.1, MIT licensed) — the same dependency Falah Mobile
/// declares for its Hijri tool. Falah Mobile's own `hijri_calendar_screen.dart`
/// is still a "Coming soon" stub and the dependency is never imported there, so
/// no code could be lifted from that project; only the dependency choice was
/// reused. The table itself is the one published by the Saudi Umm al-Qura
/// calendar authority (MCJDN month starts, ~1356–1500 AH).
///
/// ## Local date
///
/// Only the **local** calendar fields ([DateTime.year], [DateTime.month],
/// [DateTime.day]) of the supplied value are read, so the Hijri date always
/// changes together with the Gregorian date on the same slide — never at
/// midnight UTC. A TV whose clock and time zone are set to WIB (Asia/Jakarta)
/// therefore shows the Indonesian local date.
///
/// ## Institutional correction
///
/// Umm al-Qura is computed in advance, while the official Indonesian calendar
/// (Kalender Hijriah Indonesia, Kemenag) is decided by hisab and rukyat. When
/// the institution's calendar announces a different month start, the difference
/// (usually ±1 day) is applied through [hijriInstitutionOffsetDays] or the
/// `offsetDays` argument. On 2026-12-03 both calendars agree (23 Jumadil Akhir
/// 1448 H), so the offset is `0`.
library;

// `show` keeps the package from also exporting its own `HijriDate`, so the
// small value type below is the only `HijriDate` in this library.
import 'package:hijri/hijri_calendar.dart' show HijriCalendar;

/// Indonesian Hijri month names, in the spelling Kemenag uses.
const List<String> hijriMonthNamesId = <String>[
  'Muharram',
  'Safar',
  'Rabiul Awal',
  'Rabiul Akhir',
  'Jumadil Awal',
  'Jumadil Akhir',
  'Rajab',
  'Syaban',
  'Ramadan',
  'Syawal',
  'Dzulkaidah',
  'Dzulhijjah',
];

/// Days added to the computed Umm al-Qura date so the slide follows the
/// institution's official calendar. `0` means pure Umm al-Qura.
const int hijriInstitutionOffsetDays = 0;

/// A Hijri calendar date in the Indonesian (Latin) numbering.
class HijriDate {
  const HijriDate({required this.day, required this.month, required this.year});

  final int day;

  /// 1 = Muharram … 12 = Dzulhijjah.
  final int month;
  final int year;

  /// Indonesian month name, e.g. `Jumadil Akhir`.
  String get monthName {
    final index = month - 1;
    if (index < 0 || index >= hijriMonthNamesId.length) {
      return 'Bulan $month';
    }
    return hijriMonthNamesId[index];
  }

  /// `23 Jumadil Akhir 1448 H`.
  String get formatted => '$day $monthName $year H';

  @override
  bool operator ==(Object other) =>
      other is HijriDate &&
      other.day == day &&
      other.month == month &&
      other.year == year;

  @override
  int get hashCode => Object.hash(day, month, year);

  @override
  String toString() => 'HijriDate($formatted)';
}

/// Converts the local date of [moment] to its Umm al-Qura Hijri date.
///
/// [offsetDays] shifts the Gregorian day *before* conversion, which is exactly
/// how an institution corrects a month start (e.g. `-1` when the official
/// calendar started the month one day later than Umm al-Qura).
///
/// Returns `null` only if the date falls outside the bundled Umm al-Qura table
/// (before 1356 AH or after 1500 AH); the slide then reports that instead of
/// showing a guessed date.
HijriDate? hijriDateFor(
  DateTime moment, {
  int offsetDays = hijriInstitutionOffsetDays,
}) {
  // Rebuild from the date fields so a DST shift can never move the day.
  final localDate = DateTime(
    moment.year,
    moment.month,
    moment.day + offsetDays,
  );
  try {
    final hijri = HijriCalendar.fromDate(localDate);
    return HijriDate(day: hijri.hDay, month: hijri.hMonth, year: hijri.hYear);
  } on Object {
    // The package throws when the date is outside its month-start table.
    return null;
  }
}
