import 'package:intl/intl.dart';

import '../../../../core/l10n/locale_keys.g.dart';
import '../../../../core/l10n/localized_digits.dart';

/// Signature of a translate function (easy_localization's `tr`), injected so
/// the formatter can be unit tested without a widget tree.
typedef Translate = String Function(
  String key, {
  Map<String, String>? namedArgs,
});

/// Turns a publish time into a short, scannable label, as in the wireframe:
/// "Just now", "25 min ago", "2 h ago", "Yesterday", "Mon", "Jan 2".
class RelativeTimeFormatter {
  const RelativeTimeFormatter(this._translate);

  final Translate _translate;

  String format(
    DateTime publishedAt, {
    required DateTime now,
    required String languageCode,
  }) {
    final published = publishedAt.toLocal();
    final current = now.toLocal();
    final elapsed = current.difference(published);

    String count(int value) => localizeDigits('$value', languageCode);

    if (elapsed < const Duration(minutes: 1)) {
      return _translate(LocaleKeys.time_justNow);
    }
    if (elapsed < const Duration(hours: 1)) {
      return _translate(
        LocaleKeys.time_minutesAgo,
        namedArgs: {'count': count(elapsed.inMinutes)},
      );
    }

    final daysApart = _dateOnly(current)
        .difference(_dateOnly(published))
        .inDays;
    if (daysApart == 0) {
      return _translate(
        LocaleKeys.time_hoursAgo,
        namedArgs: {'count': count(elapsed.inHours)},
      );
    }
    if (daysApart == 1) return _translate(LocaleKeys.time_yesterday);
    if (daysApart < 7) {
      return localizeDigits(
        DateFormat.E(languageCode).format(published),
        languageCode,
      );
    }
    return localizeDigits(
      DateFormat.MMMd(languageCode).format(published),
      languageCode,
    );
  }

  static DateTime _dateOnly(DateTime value) =>
      DateTime(value.year, value.month, value.day);
}
