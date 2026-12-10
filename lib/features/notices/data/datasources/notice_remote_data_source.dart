import 'package:dio/dio.dart';

import '../api/notice_api_paths.dart';
import '../dto/notice_dto.dart';

/// Talks to the notices REST API. Throws [DioException] on failure; the
/// repository turns that into a typed failure.
abstract interface class NoticeRemoteDataSource {
  Future<NoticeListResponseDto> fetchNotices({bool unreadOnly = false});

  Future<ReadStateResponseDto> setReadState(String id, {required bool isRead});

  Future<ReadAllResponseDto> markAllRead();
}

/// [NoticeRemoteDataSource] over Dio. It neither knows nor cares that the
/// adapter underneath is a mock.
class DioNoticeRemoteDataSource implements NoticeRemoteDataSource {
  const DioNoticeRemoteDataSource(this._dio);

  final Dio _dio;

  @override
  Future<NoticeListResponseDto> fetchNotices({bool unreadOnly = false}) async {
    final response = await _dio.get<Map<String, dynamic>>(
      NoticeApiPaths.notices,
      queryParameters: unreadOnly
          ? {NoticeApiPaths.filterParam: NoticeApiPaths.unreadFilterValue}
          : null,
    );
    return NoticeListResponseDto.fromJson(response.data!);
  }

  @override
  Future<ReadStateResponseDto> setReadState(
    String id, {
    required bool isRead,
  }) async {
    final path = isRead
        ? NoticeApiPaths.markRead(id)
        : NoticeApiPaths.markUnread(id);
    final response = await _dio.post<Map<String, dynamic>>(path);
    return ReadStateResponseDto.fromJson(response.data!);
  }

  @override
  Future<ReadAllResponseDto> markAllRead() async {
    final response = await _dio.post<Map<String, dynamic>>(
      NoticeApiPaths.readAll,
    );
    return ReadAllResponseDto.fromJson(response.data!);
  }
}
