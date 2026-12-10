import 'package:riverpod_annotation/riverpod_annotation.dart';

import '../../domain/repositories/notice_repository.dart';
import '../../domain/usecases/get_notices.dart';
import '../../domain/usecases/mark_all_notices_read.dart';
import '../../domain/usecases/set_notice_read_state.dart';

part 'notice_dependencies.g.dart';

/// The repository as presentation sees it: an abstract [NoticeRepository].
///
/// It is deliberately unimplemented here. The composition root
/// (`app/bootstrap.dart`) overrides it with the data layer's implementation,
/// and tests override it with a fake. That is how "screens never import the
/// data layer" holds while everything stays injectable.
@Riverpod(keepAlive: true)
NoticeRepository noticeRepository(Ref ref) => throw UnimplementedError(
  'noticeRepositoryProvider must be overridden in bootstrap().',
);

@Riverpod(keepAlive: true)
GetNotices getNotices(Ref ref) =>
    GetNotices(ref.watch(noticeRepositoryProvider));

@Riverpod(keepAlive: true)
SetNoticeReadState setNoticeReadState(Ref ref) =>
    SetNoticeReadState(ref.watch(noticeRepositoryProvider));

@Riverpod(keepAlive: true)
MarkAllNoticesRead markAllNoticesRead(Ref ref) =>
    MarkAllNoticesRead(ref.watch(noticeRepositoryProvider));
