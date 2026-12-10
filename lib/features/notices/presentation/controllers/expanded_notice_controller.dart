import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'expanded_notice_controller.g.dart';

/// Id of the notice currently opened in place, or `null`.
///
/// One open notice at a time (accordion): the board stays scannable.
@riverpod
class ExpandedNoticeController extends _$ExpandedNoticeController {
  @override
  String? build() => null;

  void toggle(String noticeId) => state = state == noticeId ? null : noticeId;

  void collapse() => state = null;
}
