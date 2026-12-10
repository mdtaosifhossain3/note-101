/// Converts Western digits in [input] to the script of [languageCode].
///
/// Bangla readers expect "২ ঘণ্টা আগে", not "2 ঘণ্টা আগে". Only Bangla needs
/// conversion today; other languages are returned unchanged.
String localizeDigits(String input, String languageCode) {
  if (languageCode != 'bn') return input;

  const banglaDigits = ['০', '১', '২', '৩', '৪', '৫', '৬', '৭', '৮', '৯'];
  final buffer = StringBuffer();
  for (final rune in input.runes) {
    final char = String.fromCharCode(rune);
    final digit = int.tryParse(char);
    buffer.write(digit == null ? char : banglaDigits[digit]);
  }
  return buffer.toString();
}
