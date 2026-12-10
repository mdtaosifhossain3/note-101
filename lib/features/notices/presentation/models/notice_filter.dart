import 'package:freezed_annotation/freezed_annotation.dart';

import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice_read_filter.dart';

part 'notice_filter.freezed.dart';

/// The filter chips' state: All/Unread plus an optional category (bonus).
@freezed
abstract class NoticeFilter with _$NoticeFilter {
  const factory NoticeFilter({
    @Default(NoticeReadFilter.all) NoticeReadFilter readFilter,
    NoticeCategory? category,
  }) = _NoticeFilter;
}
