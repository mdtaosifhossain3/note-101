import 'package:dio/dio.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/api/notice_api_paths.dart';
import 'package:notice_board/features/notices/data/mock/mock_api_config.dart';
import 'package:notice_board/features/notices/data/mock/mock_notice_api_adapter.dart';
import 'package:notice_board/features/notices/data/mock/mock_notice_database.dart';

import '../../../../helpers/fakes.dart';
import '../../../../helpers/seed.dart';

void main() {
  late Dio dio;
  late FakeFailurePlan plan;
  late FakeConnectivityChecker connectivity;

  setUp(() {
    plan = FakeFailurePlan();
    connectivity = FakeConnectivityChecker();
    dio = Dio(BaseOptions(baseUrl: 'https://mock.local/api'))
      ..httpClientAdapter = MockNoticeApiAdapter(
        database: MockNoticeDatabase(
          loadSeed: () async => testSeedJson,
          clock: () => DateTime.utc(2026, 1, 15, 12),
        ),
        failurePlan: plan,
        connectivity: connectivity,
        config: MockApiConfig.instant,
      );
  });

  group('GET /notices', () {
    test('200 with { server_time, notices }', () async {
      final res = await dio.get<Map<String, dynamic>>(NoticeApiPaths.notices);
      expect(res.statusCode, 200);
      expect(res.data!['server_time'], isA<String>());
      expect(res.data!['notices'], hasLength(3));
    });

    test('?filter=unread returns only unread notices', () async {
      final res = await dio.get<Map<String, dynamic>>(
        NoticeApiPaths.notices,
        queryParameters: {'filter': 'unread'},
      );
      final notices = res.data!['notices'] as List;
      expect(notices.every((n) => n['is_read'] == false), isTrue);
      expect(notices, hasLength(2));
    });

    test('400 for an unknown filter value', () async {
      await expectLater(
        dio.get<Object>(
          NoticeApiPaths.notices,
          queryParameters: {'filter': 'weird'},
        ),
        throwsA(_hasStatus(400)),
      );
    });

    test('debug switch: serve empty list', () async {
      plan.serveEmptyList = true;
      final res = await dio.get<Map<String, dynamic>>(NoticeApiPaths.notices);
      expect(res.data!['notices'], isEmpty);
    });

    test('debug switch: fails the next load once, then recovers', () async {
      plan.failNextLoad = true;
      await expectLater(
        dio.get<Object>(NoticeApiPaths.notices),
        throwsA(_hasStatus(503)),
      );
      final res = await dio.get<Object>(NoticeApiPaths.notices);
      expect(res.statusCode, 200);
    });

    test('offline -> connection error', () async {
      connectivity.online = false;
      await expectLater(
        dio.get<Object>(NoticeApiPaths.notices),
        throwsA(
          isA<DioException>().having(
            (e) => e.type,
            'type',
            DioExceptionType.connectionError,
          ),
        ),
      );
    });
  });

  group('POST /notices/{id}/read', () {
    test('200 with { id, is_read: true } and the next GET sees it', () async {
      final res = await dio.post<Map<String, dynamic>>(
        NoticeApiPaths.markRead('n_001'),
      );
      expect(res.data, {'id': 'n_001', 'is_read': true});

      final unread = await dio.get<Map<String, dynamic>>(
        NoticeApiPaths.notices,
        queryParameters: {'filter': 'unread'},
      );
      expect((unread.data!['notices'] as List).map((n) => n['id']), [
        'n_003',
      ]);
    });

    test('404 for an unknown notice', () async {
      await expectLater(
        dio.post<Object>(NoticeApiPaths.markRead('missing')),
        throwsA(_hasStatus(404)),
      );
    });

    test('debug switch: fails the next save once', () async {
      plan.failNextSave = true;
      await expectLater(
        dio.post<Object>(NoticeApiPaths.markRead('n_001')),
        throwsA(_hasStatus(503)),
      );
      final res = await dio.post<Object>(NoticeApiPaths.markRead('n_001'));
      expect(res.statusCode, 200);
    });
  });

  test('POST /notices/{id}/unread -> { id, is_read: false }', () async {
    final res = await dio.post<Map<String, dynamic>>(
      NoticeApiPaths.markUnread('n_002'),
    );
    expect(res.data, {'id': 'n_002', 'is_read': false});
  });

  test('POST /notices/read-all -> { updated: <count> }', () async {
    final res = await dio.post<Map<String, dynamic>>(NoticeApiPaths.readAll);
    expect(res.data, {'updated': 2});
  });

  test('unknown route -> 404', () async {
    await expectLater(
      dio.get<Object>('/nothing-here'),
      throwsA(_hasStatus(404)),
    );
  });
}

Matcher _hasStatus(int status) => isA<DioException>().having(
  (e) => e.response?.statusCode,
  'statusCode',
  status,
);
