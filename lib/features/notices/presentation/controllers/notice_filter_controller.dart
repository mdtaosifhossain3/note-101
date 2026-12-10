import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/entities/notice_category.dart';
import '../../domain/entities/notice_read_filter.dart';
import '../models/notice_filter.dart';

part 'notice_filter_controller.g.dart';

/// State of the filter chips.
@riverpod
class NoticeFilterController extends _$NoticeFilterController {
  @override
  NoticeFilter build() => const NoticeFilter();

  void selectReadFilter(NoticeReadFilter readFilter) =>
      state = state.copyWith(readFilter: readFilter);

  /// Tapping the selected category again clears it.
  void toggleCategory(NoticeCategory category) => state = state.copyWith(
    category: state.category == category ? null : category,
  );
}
