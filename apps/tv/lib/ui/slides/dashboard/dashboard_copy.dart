/// Approved / required copy for Slide 2.
///
/// Card titles and empty-state sentences come from DESIGN_SPECIFICATION
/// §12.9.5, which is the source of truth for the six areas. Everything else here
/// is presentational scaffolding for the dashboard and is still PROPOSED.
///
/// The preview marker exists because the visual stage renders sample data, not
/// production data: it must never be mistaken for a live dashboard.
library;

abstract final class DashboardCopy {
  // Chrome.
  static const String brandWordmark = 'ELFAN TV';
  static const String brandSystem = 'SMART PESANTREN SYSTEM';
  static const String slideTitle = 'Dashboard Aktivitas Hari Ini';
  static const String clockZone = 'WIB';
  static const String clockCaption = 'Waktu setempat';

  /// Shown in the footer while the slide renders sample data.
  static const String previewBadge = 'PRATINJAU · DATA CONTOH';

  // Section names.
  static const String cardActivity = 'Aktivitas Santri';
  static const String cardPrayer = 'Jadwal Salat';
  static const String cardAudio = 'ELFAN Smart Audio';
  static const String cardSpotlight = 'Informasi Santri';
  static const String cardQuote = 'Kata Mutiara';
  static const String cardAgenda = 'Jadwal Akademik';

  // Activity panel.
  static const String activityLive = 'Sedang berlangsung';
  static const String activityNow = 'Aktivitas saat ini';
  static const String activityNext = 'Berikutnya';
  static const String activityTeacher = 'Pengajar';
  static const String activityGroup = 'Kelas';
  static const String activityTeacherFallback = 'Pengajar belum ditentukan';
  static const String activityGroupFallback = 'Kelompok belum ditentukan';

  // Prayer panel.
  static const String prayerNext = 'berikutnya';
  static const String prayerNextCaption = 'Berikutnya';
  static const String prayerSampleNote = 'Jadwal contoh · belum tervalidasi';

  /// `dalam 2 j 05 m` — remaining time to the next prayer.
  static String prayerRemaining(int hours, int minutes) {
    if (hours <= 0 && minutes <= 0) return 'segera';
    if (hours <= 0) return 'dalam $minutes m';
    final mm = minutes.toString().padLeft(2, '0');
    return 'dalam $hours j $mm m';
  }

  // Audio panel.
  static const String audioNowPlaying = 'Sedang diputar';
  static const String audioStandby = 'Standby';
  static const String audioNext = 'Berikutnya';
  static const String audioServices = 'Layanan audio';
  static const String audioServicePlaying = 'aktif';
  static const String audioServiceIdle = 'siaga';

  // Spotlight panel.
  static const String attendanceTitle = 'Kehadiran bulan ini';
  static const String attendanceCaption = 'hadir';
  static const String attendanceFallback = 'Belum tersedia';

  // Agenda panel.
  static const String agendaStatusDone = 'Selesai';
  static const String agendaStatusLive = 'Berlangsung';
  static const String agendaStatusNext = 'Berikutnya';

  // Empty states (DESIGN_SPECIFICATION §12.9.5, verbatim).
  static const String emptyActivity = 'Belum ada aktivitas hari ini';
  static const String emptyPrayer = 'Jadwal salat belum tersedia';
  static const String emptyAudio = 'Layanan audio belum tersedia';
  static const String emptySpotlight = 'Belum ada data spotlight';
  static const String emptyQuote = 'Belum ada kutipan';
  static const String emptyAgenda = 'Tidak ada agenda akademik hari ini';

  /// One quiet line under an empty-state sentence.
  static const String emptyHint = 'Sumber data belum tersedia';

  // Loading / error scaffolding.
  static const String loadingLabel = 'Memuat data…';
  static const String errorLabel = 'Data gagal dimuat';
  static const String errorHint = 'Akan dicoba lagi pada siklus berikutnya';

  /// `+N kegiatan lain` when the day has more than three agenda entries.
  static String moreAgenda(int count) => '+$count kegiatan lain';
}
