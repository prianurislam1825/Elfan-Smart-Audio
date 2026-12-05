/// Approved Slide 1 copy.
///
/// Every string here is the text approved by the Product Owner (revision of
/// 2026-12-03, DESIGN_SPECIFICATION §12.9.4). That revision removed the
/// "Welcome / Salam" title, the Latin transliteration and the Indonesian
/// welcome sentence, and replaced the Hijri placeholder with the real date.
/// The slide therefore carries:
///
/// * the basmalah and **one complete Arabic greeting** (no Latin
///   transliteration, no Indonesian translation, no title);
/// * the two official logos and the system identity;
/// * the live clock and the computed Hijri date.
///
/// The TV location stays an explicit placeholder until its configuration
/// exists; the Hijri date is **computed** (see `core/format/hijri_date.dart`).
abstract final class WelcomeCopy {
  static const String appName = 'ELFAN TV';

  static const String basmalah = 'بِسْمِ اللَّهِ الرَّحْمَٰنِ الرَّحِيمِ';

  /// The complete greeting as one string, exactly as approved.
  static const String arabicGreeting =
      'السَّلَامُ عَلَيْكُمْ وَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ';

  /// The same greeting split into two balanced display lines.
  ///
  /// Arabic line breaking is a typographic decision, not a content change: the
  /// words and their order are identical to [arabicGreeting] (asserted by a
  /// test). Two deliberate lines read better on a 10-foot display than a
  /// greedy wrap that could leave one word alone on the second line.
  static const String arabicGreetingDisplay =
      'السَّلَامُ عَلَيْكُمْ\nوَرَحْمَةُ اللَّهِ وَبَرَكَاتُهُ';

  static const String systemName = 'ELFAN Smart Audio';

  static const String locationPlaceholder = 'Lokasi TV · belum dikonfigurasi';
  static const String hijriLabel = 'Tanggal Hijriah';

  static const String alwusthoLogoAsset = 'assets/branding/logo alwustho.png';
  static const String alwusthoLogoLabel = 'Logo Alwustho Technologies';
  static const String alwusthoWordmark = 'Alwustho';

  static const String elfanLogoAsset =
      'assets/branding/Elfan AI Academy Logo Transparent 2.png';
  static const String elfanLogoLabel = 'Logo Elfan AI Academy';
  static const String elfanWordmark = 'Elfan AI Academy';
}
