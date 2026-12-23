/// Presentation models for Slide 2.
///
/// These are **view models only**: no JSON, no endpoint, no network. Each of
/// the six panels takes its snapshot from this file, so wiring the real sources
/// later (ELFAN Prayer Engine, ELFAN Core, SI SEKOLAH) means replacing the data
/// provider, not the widget tree.
///
/// The source of each area is still open (DESIGN_SPECIFICATION §12.9.5): A uses
/// the daily santri activity schedule, B the ELFAN Prayer Engine, C the ELFAN
/// audio service, D and F SI SEKOLAH, E ELFAN Core.
library;

/// Visual state of one panel. Every panel owns its state, so an unavailable
/// source only empties its own panel and never shifts the grid.
enum CardDataState { ready, loading, empty, error }

/// One santri daily activity (panel A). Times are already formatted strings:
/// the clock and the schedule provider own the formatting, not the card.
class StudentActivity {
  const StudentActivity({
    required this.startLabel,
    required this.endLabel,
    required this.title,
    this.teacher,
    this.groupLabel,
  });

  final String startLabel;
  final String endLabel;
  final String title;

  /// Teacher or pembimbing when the source provides one.
  final String? teacher;

  /// Class or group, e.g. `Kelas 8A`.
  final String? groupLabel;

  /// `13.00–14.30`.
  String get timeRange => '$startLabel–$endLabel';
}

/// Panel A payload: what is happening now and what happens next.
class ActivitySnapshot {
  const ActivitySnapshot({required this.current, required this.next});

  final StudentActivity current;
  final StudentActivity next;
}

/// One of the five daily prayers (panel B).
class PrayerTime {
  const PrayerTime({
    required this.name,
    required this.timeLabel,
    this.isCurrent = false,
    this.isNext = false,
  });

  final String name;
  final String timeLabel;

  /// The prayer whose window is open right now.
  final bool isCurrent;

  /// The next prayer to be called.
  final bool isNext;
}

/// Panel B payload.
class PrayerSnapshot {
  const PrayerSnapshot({required this.times});

  final List<PrayerTime> times;
}

/// Audio service state in the panel C service list.
enum AudioServiceState { playing, queued, idle }

/// One audio service row of panel C.
class AudioService {
  const AudioService({required this.label, required this.state});

  final String label;
  final AudioServiceState state;
}

/// Panel C payload.
class AudioSnapshot {
  const AudioSnapshot({
    required this.headline,
    required this.detail,
    required this.services,
  });

  /// What is playing now, e.g. `Murottal · Ar-Rahman`.
  final String headline;

  /// What comes after it, e.g. the next adhan.
  final String detail;

  final List<AudioService> services;
}

/// Panel D payload (SI SEKOLAH).
class StudentSpotlight {
  const StudentSpotlight({
    required this.initials,
    required this.name,
    required this.classLabel,
    required this.attendanceLabel,
    required this.note,
    this.attendancePercent,
  });

  final String initials;
  final String name;

  /// `Kelas 8A · Asrama Al-Ghazali`.
  final String classLabel;

  /// Headline attendance figure, e.g. `Kehadiran 96%`.
  final String attendanceLabel;

  /// Supporting line, e.g. `Hadir 24 hari · izin 1 hari`.
  final String note;

  /// 0–100, for the attendance ring. `null` when the source has no percentage;
  /// the ring is then drawn as an empty track, never as a guessed value.
  final int? attendancePercent;
}

/// Panel E payload (ELFAN Core).
class InspiringQuote {
  const InspiringQuote({required this.text, required this.source});

  final String text;

  /// `HR. Bukhari · hadis pilihan`.
  final String source;
}

/// One academic agenda entry (panel F, SI SEKOLAH).
class AgendaEntry {
  const AgendaEntry({required this.timeLabel, required this.title});

  final String timeLabel;
  final String title;
}

/// Panel F payload. At most three entries are shown; the rest is summarised.
class AgendaSnapshot {
  const AgendaSnapshot({required this.entries, this.moreCount = 0});

  final List<AgendaEntry> entries;

  /// Number of further entries not shown, rendered as `+N kegiatan lain`.
  final int moreCount;
}

/// Per-panel states. Defaults to [CardDataState.ready] so a panel only shows a
/// non-ready state when its own source says so.
class DashboardCardStates {
  const DashboardCardStates({
    this.activity = CardDataState.ready,
    this.prayer = CardDataState.ready,
    this.audio = CardDataState.ready,
    this.spotlight = CardDataState.ready,
    this.quote = CardDataState.ready,
    this.agenda = CardDataState.ready,
  });

  /// Uniform state, used by the preview harness to inspect one state at a time.
  const DashboardCardStates.all(CardDataState state)
    : activity = state,
      prayer = state,
      audio = state,
      spotlight = state,
      quote = state,
      agenda = state;

  final CardDataState activity;
  final CardDataState prayer;
  final CardDataState audio;
  final CardDataState spotlight;
  final CardDataState quote;
  final CardDataState agenda;
}

/// Everything Slide 2 renders for one refresh cycle.
class DashboardData {
  const DashboardData({
    required this.activity,
    required this.prayer,
    required this.audio,
    required this.spotlight,
    required this.quote,
    required this.agenda,
  });

  final ActivitySnapshot activity;
  final PrayerSnapshot prayer;
  final AudioSnapshot audio;
  final StudentSpotlight spotlight;
  final InspiringQuote quote;
  final AgendaSnapshot agenda;
}
