/// The kinds of notice a school publishes. Drives the category icon and the
/// (bonus) category filter chips.
enum NoticeCategory {
  exams('exams'),
  classes('classes'),
  general('general');

  const NoticeCategory(this.key);

  /// Wire value used by the API.
  final String key;

  /// Parses an API value. Unknown categories fall back to [general] so a new
  /// server-side category never crashes an older app.
  static NoticeCategory fromKey(String key) => NoticeCategory.values.firstWhere(
    (c) => c.key == key,
    orElse: () => NoticeCategory.general,
  );
}
