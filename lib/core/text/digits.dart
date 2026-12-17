/// Western digits, spaces dropped: «٥٠٠٠ ١٢٣٤» → 50001234.
///
/// The staff may type a number in either digit set; the data and the
/// search compare Western digits only.
String latinDigits(String text) => String.fromCharCodes(
  text.runes
      .where((c) => c != 0x20 && c != 0xA0)
      // U+0660 … U+0669 are the Eastern Arabic digits.
      .map((c) => c >= 0x0660 && c <= 0x0669 ? c - 0x0660 + 0x30 : c),
);
