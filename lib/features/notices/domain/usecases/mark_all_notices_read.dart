import '../../../../core/result/result.dart';
import '../repositories/notice_repository.dart';

/// Marks the whole board as read ("Mark all read").
class MarkAllNoticesRead {
  const MarkAllNoticesRead(this._repository);

  final NoticeRepository _repository;

  Future<Result<int>> call() => _repository.markAllAsRead();
}
