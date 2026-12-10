import 'package:freezed_annotation/freezed_annotation.dart';

part 'notice_dto.freezed.dart';
part 'notice_dto.g.dart';

/// Wire format of a notice, exactly as the API sends it (snake_case keys are
/// mapped by build.yaml's `field_rename: snake`).
@freezed
abstract class NoticeDto with _$NoticeDto {
  const factory NoticeDto({
    required String id,
    required String category,
    required String titleEn,
    required String titleBn,
    required String bodyEn,
    required String bodyBn,
    required DateTime publishedAt,
    required bool isRead,
    String? attachmentUrl,
  }) = _NoticeDto;

  factory NoticeDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeDtoFromJson(json);
}

/// `GET /notices` response: `{ server_time, notices: [...] }`.
@freezed
abstract class NoticeListResponseDto with _$NoticeListResponseDto {
  const factory NoticeListResponseDto({
    required DateTime serverTime,
    required List<NoticeDto> notices,
  }) = _NoticeListResponseDto;

  factory NoticeListResponseDto.fromJson(Map<String, dynamic> json) =>
      _$NoticeListResponseDtoFromJson(json);
}

/// `POST /notices/{id}/read|unread` response: `{ id, is_read }`.
@freezed
abstract class ReadStateResponseDto with _$ReadStateResponseDto {
  const factory ReadStateResponseDto({
    required String id,
    required bool isRead,
  }) = _ReadStateResponseDto;

  factory ReadStateResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadStateResponseDtoFromJson(json);
}

/// `POST /notices/read-all` response: `{ updated: <count> }`.
@freezed
abstract class ReadAllResponseDto with _$ReadAllResponseDto {
  const factory ReadAllResponseDto({required int updated}) =
      _ReadAllResponseDto;

  factory ReadAllResponseDto.fromJson(Map<String, dynamic> json) =>
      _$ReadAllResponseDtoFromJson(json);
}
