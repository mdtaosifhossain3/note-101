import 'dart:convert';
import 'dart:typed_data';

import 'package:dio/dio.dart';

import '../../../../core/debug/mock_failure_plan.dart';
import '../../../../core/network/connectivity_checker.dart';
import '../api/notice_api_paths.dart';
import 'mock_api_config.dart';
import 'mock_notice_database.dart';

/// A Dio [HttpClientAdapter] that plays the notices REST API locally.
///
/// Plugged in at the very bottom of Dio, so everything above it (data source,
/// interceptors, JSON decoding, error handling) runs exactly as it would
/// against a real server. Removing this adapter is all it takes to go live.
///
/// Behaviour:
/// * Waits [MockApiConfig.loadLatency] / [MockApiConfig.saveLatency] before
///   answering, so loading states are visible.
/// * Offline device -> `DioExceptionType.connectionError` (error state).
/// * Debug switches ([MockFailurePlan]) make the next load or save fail once
///   with `503`, and can serve an empty list. No random errors.
class MockNoticeApiAdapter implements HttpClientAdapter {
  MockNoticeApiAdapter({
    required MockNoticeDatabase database,
    required MockFailurePlan failurePlan,
    required ConnectivityChecker connectivity,
    this.config = const MockApiConfig(),
  }) : _database = database,
       _plan = failurePlan,
       _connectivity = connectivity;

  final MockNoticeDatabase _database;
  final MockFailurePlan _plan;
  final ConnectivityChecker _connectivity;
  final MockApiConfig config;

  @override
  Future<ResponseBody> fetch(
    RequestOptions options,
    Stream<Uint8List>? requestStream,
    Future<void>? cancelFuture,
  ) async {
    final isLoad = options.method.toUpperCase() == 'GET';
    await Future<void>.delayed(
      isLoad ? config.loadLatency : config.saveLatency,
    );

    if (!await _connectivity.isOnline) {
      throw DioException.connectionError(
        requestOptions: options,
        reason: 'The device is offline.',
      );
    }
    return _route(options);
  }

  /// Matches `METHOD /path` to a handler.
  Future<ResponseBody> _route(RequestOptions options) async {
    final method = options.method.toUpperCase();
    final segments = Uri.parse(options.path).pathSegments;

    // GET /notices[?filter=unread]
    if (method == 'GET' && _matches(segments, ['notices'])) {
      return _listNotices(options.queryParameters);
    }
    // POST /notices/read-all  (checked before /notices/{id}/read)
    if (method == 'POST' && _matches(segments, ['notices', 'read-all'])) {
      return _markAllRead();
    }
    // POST /notices/{id}/read  |  POST /notices/{id}/unread
    if (method == 'POST' &&
        segments.length == 3 &&
        segments.first == 'notices' &&
        (segments.last == 'read' || segments.last == 'unread')) {
      return _setReadState(segments[1], isRead: segments.last == 'read');
    }
    return _error(404, 'not_found', 'No route for $method ${options.path}.');
  }

  Future<ResponseBody> _listNotices(Map<String, dynamic> query) async {
    if (_plan.takeLoadFailure()) return _unavailable();

    final filter = query[NoticeApiPaths.filterParam];
    if (filter != null && filter != NoticeApiPaths.unreadFilterValue) {
      return _error(400, 'bad_filter', 'Unknown filter "$filter".');
    }

    // EMPTY-STATE DEMO (brief: "Comment out the Mock API response"):
    // comment out the next statement and uncomment the line below it.
    final notices = _plan.serveEmptyList
        ? const <Map<String, dynamic>>[]
        : await _database.listNotices(unreadOnly: filter != null);
    // const notices = <Map<String, dynamic>>[];

    return _json(200, {
      'server_time': (await _database.serverTime()).toIso8601String(),
      'notices': notices,
    });
  }

  Future<ResponseBody> _setReadState(String id, {required bool isRead}) async {
    if (_plan.takeSaveFailure()) return _unavailable();

    final found = await _database.setReadState(id, isRead: isRead);
    if (!found) return _error(404, 'not_found', 'Notice "$id" not found.');
    return _json(200, {'id': id, 'is_read': isRead});
  }

  Future<ResponseBody> _markAllRead() async {
    if (_plan.takeSaveFailure()) return _unavailable();
    return _json(200, {'updated': await _database.markAllRead()});
  }

  bool _matches(List<String> segments, List<String> expected) =>
      segments.length == expected.length &&
      Iterable<int>.generate(
        expected.length,
      ).every((i) => segments[i] == expected[i]);

  ResponseBody _unavailable() => _error(
    503,
    'service_unavailable',
    'Simulated failure from the debug switch.',
  );

  ResponseBody _error(int status, String code, String message) => _json(
    status,
    {
      'error': {'code': code, 'message': message},
    },
  );

  ResponseBody _json(int status, Object body) => ResponseBody.fromString(
    jsonEncode(body),
    status,
    headers: {
      Headers.contentTypeHeader: [Headers.jsonContentType],
    },
  );

  @override
  void close({bool force = false}) {}
}
