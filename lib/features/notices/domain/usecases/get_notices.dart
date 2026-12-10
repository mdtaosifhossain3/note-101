import '../../../../core/result/result.dart';
import '../entities/notice.dart';
import '../entities/notice_read_filter.dart';
import '../repositories/notice_repository.dart';

/// Loads the notice board.
class GetNotices {
  const GetNotices(this._repository);

  final NoticeRepository _repository;

  Future<Result<List<Notice>>> call({
    NoticeReadFilter filter = NoticeReadFilter.all,
  }) => _repository.fetchNotices(filter: filter);
}
