/// Named Unicode isolates for mixed-direction text. Built from code points
/// so no direction character ever sits in source (the analyzer flags them,
/// escaped or not).
abstract final class BidiIsolate {
  /// LEFT-TO-RIGHT ISOLATE (U+2066).
  static final lri = String.fromCharCode(0x2066);

  /// POP DIRECTIONAL ISOLATE (U+2069).
  static final pdi = String.fromCharCode(0x2069);

  /// FIRST STRONG ISOLATE (U+2068).
  static final fsi = String.fromCharCode(0x2068);

  /// LEFT-TO-RIGHT MARK (U+200E).
  static final lrm = String.fromCharCode(0x200E);

  /// [text] kept left-to-right inside Arabic: phone numbers, emails, links.
  static String ltr(String text) => '$lri$text$pdi';

  /// [text] in its own direction, so an Arabic name keeps its place in an
  /// English sentence (and the other way round).
  static String auto(String text) => '$fsi$text$pdi';
}
