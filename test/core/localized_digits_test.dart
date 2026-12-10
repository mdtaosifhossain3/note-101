import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/l10n/localized_digits.dart';

void main() {
  test('converts digits to Bangla for bn', () {
    expect(localizeDigits('2 h · 10:45', 'bn'), '২ h · ১০:৪৫');
  });

  test('leaves other languages untouched', () {
    expect(localizeDigits('2 h ago', 'en'), '2 h ago');
  });
}
