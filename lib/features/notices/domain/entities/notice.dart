import 'package:freezed_annotation/freezed_annotation.dart';

import 'localized_text.dart';
import 'notice_category.dart';

part 'notice.freezed.dart';

/// A notice shown on the board. The core entity of this feature.
///
/// Immutable: every change (e.g. marking read) produces a new instance, which
/// is what makes optimistic updates and rollbacks safe and simple.
@freezed
abstract class Notice with _$Notice {
  const Notice._();

  const factory Notice({
    required String id,
    required NoticeCategory category,
    required LocalizedText title,
    required LocalizedText body,
    required DateTime publishedAt,
    required bool isRead,

    /// Optional link (PDF, form, ...). Shown as an attachment chip.
    Uri? attachmentUrl,
  }) = _Notice;

  bool get hasAttachment => attachmentUrl != null;

  /// Returns a copy with the given read state.
  Notice withReadState({required bool isRead}) => copyWith(isRead: isRead);
}
