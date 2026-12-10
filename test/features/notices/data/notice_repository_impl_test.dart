import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/core/error/app_failure.dart';
import 'package:notice_board/core/result/result.dart';
import 'package:notice_board/features/notices/data/datasources/notice_read_state_store.dart';
import 'package:notice_board/features/notices/data/datasources/notice_remote_data_source.dart';
import 'package:notice_board/features/notices/data/dto/notice_dto.dart';
import 'package:notice_board/features/notices/data/repositories/notice_repository_impl.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/domain/entities/notice_category.dart';
import 'package:notice_board/features/notices/domain/entities/notice_read_filter.dart';

/// In-memory remote data source with a switchable failure.
class _FakeRemote implements NoticeRemoteDataSource {
  Object? nextError;
  bool? lastUnreadOnly;
  final List<NoticeDto> notices = [
    _dto('n_old', DateTime.utc(2026, 1, 10), isRead: false),
    _dto('n_new', DateTime.utc(2026, 1, 15), isRead: false),
    _dto('n_mid', DateTime.utc(2026, 1, 12), isRead: true),
  ];

  void _throwIfNeeded() {
    final error = nextError;
    nextError = null;
    if (error != null) throw error;
  }

  @override
  Future<NoticeListResponseDto> fetchNotices({bool unreadOnly = false}) async {
    _throwIfNeeded();
    lastUnreadOnly = unreadOnly;
    return NoticeListResponseDto(
      serverTime: DateTime.utc(2026, 1, 15),
      notices: unreadOnly ? notices.where((n) => !n.isRead).toList() : notices,
    );
  }

  @override
  Future<ReadStateResponseDto> setReadState(
    String id, {
    required bool isRead,
  }) async {
    _throwIfNeeded();
    return ReadStateResponseDto(id: id, isRead: isRead);
  }

  @override
  Future<ReadAllResponseDto> markAllRead() async {
    _throwIfNeeded();
    return const ReadAllResponseDto(updated: 2);
  }
}

class _MemoryStore implements NoticeReadStateStore {
  final Map<String, bool> flags = {};

  @override
  Map<String, bool> readFlags() => Map.of(flags);

  @override
  Future<void> saveFlags(Map<String, bool> changes) async =>
      flags.addAll(changes);
}

NoticeDto _dto(String id, DateTime at, {required bool isRead}) => NoticeDto(
  id: id,
  category: 'exams',
  titleEn: 'Title $id',
  titleBn: 'শিরোনাম $id',
  bodyEn: 'Body $id',
  bodyBn: 'বিবরণ $id',
  publishedAt: at,
  isRead: isRead,
);

DioException _offline() => DioException(
  requestOptions: RequestOptions(),
  type: DioExceptionType.connectionError,
);

void main() {
  late _FakeRemote remote;
  late _MemoryStore store;
  late NoticeRepositoryImpl repository;

  setUp(() {
    remote = _FakeRemote();
    store = _MemoryStore();
    repository = NoticeRepositoryImpl(remote: remote, readStateStore: store);
  });

  List<Notice> unwrap(Result<List<Notice>> result) => switch (result) {
    Ok(:final value) => value,
    Err(:final failure) => fail('Expected Ok, got $failure'),
  };

  group('fetchNotices', () {
    test('maps DTOs to domain notices, newest first', () async {
      final notices = unwrap(await repository.fetchNotices());
      expect(notices.map((n) => n.id), ['n_new', 'n_mid', 'n_old']);
      expect(notices.first.category, NoticeCategory.exams);
      expect(notices.first.title.bn, 'শিরোনাম n_new');
    });

    test('locally saved read flags win (they survive a restart)', () async {
      store.flags.addAll({'n_old': true, 'n_mid': false});
      final notices = unwrap(await repository.fetchNotices());
      final byId = {for (final n in notices) n.id: n.isRead};
      expect(byId, {'n_new': false, 'n_mid': false, 'n_old': true});
    });

    test('unread filter asks the API and drops locally read ones', () async {
      store.flags['n_old'] = true;
      final notices = unwrap(
        await repository.fetchNotices(filter: NoticeReadFilter.unread),
      );
      expect(remote.lastUnreadOnly, isTrue);
      expect(notices.map((n) => n.id), ['n_new']);
    });

    test('offline -> NetworkFailure, never a raw exception', () async {
      remote.nextError = _offline();
      final result = await repository.fetchNotices();
      expect(result, isA<Err<List<Notice>>>());
      expect((result as Err).failure, isA<NetworkFailure>());
    });
  });

  group('read state', () {
    test('markAsRead saves the flag locally after the server agrees', () async {
      final result = await repository.markAsRead('n_new');
      expect(result.isOk, isTrue);
      expect(store.flags, {'n_new': true});
    });

    test('markAsRead failure leaves local storage untouched', () async {
      remote.nextError = DioException(
        requestOptions: RequestOptions(),
        type: DioExceptionType.badResponse,
        response: Response(requestOptions: RequestOptions(), statusCode: 503),
      );
      final result = await repository.markAsRead('n_new');
      expect((result as Err).failure, isA<ServerFailure>());
      expect(store.flags, isEmpty);
    });

    test('markAsUnread saves false', () async {
      await repository.markAsUnread('n_mid');
      expect(store.flags, {'n_mid': false});
    });

    test('markAllAsRead saves every known notice as read', () async {
      await repository.fetchNotices();
      final result = await repository.markAllAsRead();
      expect((result as Ok<int>).value, 2);
      expect(store.flags, {'n_new': true, 'n_mid': true, 'n_old': true});
    });
  });
}
