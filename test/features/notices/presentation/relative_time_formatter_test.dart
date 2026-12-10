import 'package:flutter_test/flutter_test.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'package:notice_board/core/l10n/locale_keys.g.dart';
import 'package:notice_board/features/notices/presentation/formatters/relative_time_formatter.dart';

void main() {
  setUpAll(() => initializeDateFormatting());

  // Fake translator: "key" or "key:count" so assertions stay readable.
  String translate(String key, {Map<String, String>? namedArgs}) =>
      namedArgs == null ? key : '$key:${namedArgs['count']}';

  final formatter = RelativeTimeFormatter(translate);
  final now = DateTime(2026, 1, 15, 14); // Thursday 2 PM, local time.

  String format(DateTime at, [String locale = 'en']) =>
      formatter.format(at, now: now, languageCode: locale);

  test('under a minute -> just now', () {
    expect(
      format(now.subtract(const Duration(seconds: 20))),
      LocaleKeys.time_justNow,
    );
  });

  test('future timestamps (clock skew) -> just now', () {
    expect(
      format(now.add(const Duration(minutes: 3))),
      LocaleKeys.time_justNow,
    );
  });

  test('under an hour -> minutes', () {
    expect(
      format(now.subtract(const Duration(minutes: 25))),
      '${LocaleKeys.time_minutesAgo}:25',
    );
  });

  test('earlier today -> hours', () {
    expect(
      format(now.subtract(const Duration(hours: 2))),
      '${LocaleKeys.time_hoursAgo}:2',
    );
  });

  test('previous calendar day -> yesterday', () {
    expect(format(DateTime(2026, 1, 14, 9)), LocaleKeys.time_yesterday);
  });

  test('within a week -> short weekday', () {
    expect(format(DateTime(2026, 1, 12, 9)), 'Mon');
  });

  test('older -> short date', () {
    expect(format(DateTime(2026, 1, 2, 9)), 'Jan 2');
  });

  test('Bangla uses Bangla digits', () {
    expect(
      format(now.subtract(const Duration(minutes: 25)), 'bn'),
      '${LocaleKeys.time_minutesAgo}:২৫',
    );
  });
}
