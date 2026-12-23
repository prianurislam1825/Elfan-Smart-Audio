import 'dashboard_models.dart';

/// **Sample data for the visual stage only.**
///
/// Every value here is invented, was not taken from SI SEKOLAH, ELFAN Core, or
/// any prayer source, and must not be shipped as a live dashboard. The preview
/// harness marks it with the footer badge `PRATINJAU · DATA CONTOH`
/// (`DashboardCopy.previewBadge`) so it can never be mistaken for production.
///
/// Prayer times are example values only: the ELFAN Prayer Engine does not exist
/// yet and the official Sukoharjo schedule has not been validated, so these
/// numbers carry no authority (see the S0/S1 plan notes).
///
/// The agenda times are chosen to line up with the activity panel: the running
/// 13.00 entry is the current activity and the 14.30 entry is the next one.
abstract final class DashboardPreviewData {
  static const DashboardData dashboard = DashboardData(
    activity: ActivitySnapshot(
      current: StudentActivity(
        startLabel: '13.00',
        endLabel: '14.30',
        title: 'Kajian Kitab',
        teacher: 'Ust. Ahmad Fauzi',
        groupLabel: 'Kelas 8A',
      ),
      next: StudentActivity(
        startLabel: '14.30',
        endLabel: '15.30',
        title: 'Halaqah Tahfiz',
        teacher: 'Ustzh. Nur Aisyah',
        groupLabel: 'Kelompok Al-Ghazali',
      ),
    ),
    prayer: PrayerSnapshot(
      times: [
        PrayerTime(name: 'Subuh', timeLabel: '04.35'),
        PrayerTime(name: 'Zuhur', timeLabel: '11.50'),
        PrayerTime(name: 'Asar', timeLabel: '15.10', isNext: true),
        PrayerTime(name: 'Magrib', timeLabel: '17.55'),
        PrayerTime(name: 'Isya', timeLabel: '19.05'),
      ],
    ),
    audio: AudioSnapshot(
      headline: 'Murottal · Ar-Rahman',
      detail: 'Adzan Asar · 15.10',
      services: [
        AudioService(label: 'Murottal', state: AudioServiceState.playing),
        AudioService(label: 'Kajian', state: AudioServiceState.idle),
        AudioService(label: 'Adzan', state: AudioServiceState.queued),
        AudioService(label: 'Iqamah', state: AudioServiceState.queued),
        AudioService(label: 'Pengingat Salat', state: AudioServiceState.idle),
        AudioService(label: 'Bel Pergantian', state: AudioServiceState.idle),
      ],
    ),
    spotlight: StudentSpotlight(
      initials: 'FH',
      name: 'Fathan Hakim',
      classLabel: 'Kelas 8A · Asrama Al-Ghazali',
      attendanceLabel: 'Kehadiran bulan ini 96%',
      note: 'Hadir 24 hari · izin 1 hari',
      attendancePercent: 96,
    ),
    quote: InspiringQuote(
      text:
          'Sebaik-baik kalian adalah yang belajar Al-Qur\'an dan '
          'mengajarkannya.',
      source: 'HR. Bukhari · contoh kutipan',
    ),
    agenda: AgendaSnapshot(
      entries: [
        AgendaEntry(timeLabel: '07.30', title: 'Tahfiz Al-Qur\'an'),
        AgendaEntry(timeLabel: '13.00', title: 'Kajian Kitab Safinah'),
        AgendaEntry(timeLabel: '14.30', title: 'Halaqah Tahfiz'),
      ],
      moreCount: 2,
    ),
  );
}
