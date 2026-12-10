// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dto.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

_NoticeDto _$NoticeDtoFromJson(Map<String, dynamic> json) => _NoticeDto(
  id: json['id'] as String,
  category: json['category'] as String,
  titleEn: json['title_en'] as String,
  titleBn: json['title_bn'] as String,
  bodyEn: json['body_en'] as String,
  bodyBn: json['body_bn'] as String,
  publishedAt: DateTime.parse(json['published_at'] as String),
  isRead: json['is_read'] as bool,
  attachmentUrl: json['attachment_url'] as String?,
);

Map<String, dynamic> _$NoticeDtoToJson(_NoticeDto instance) =>
    <String, dynamic>{
      'id': instance.id,
      'category': instance.category,
      'title_en': instance.titleEn,
      'title_bn': instance.titleBn,
      'body_en': instance.bodyEn,
      'body_bn': instance.bodyBn,
      'published_at': instance.publishedAt.toIso8601String(),
      'is_read': instance.isRead,
      'attachment_url': instance.attachmentUrl,
    };

_NoticeListResponseDto _$NoticeListResponseDtoFromJson(
  Map<String, dynamic> json,
) => _NoticeListResponseDto(
  serverTime: DateTime.parse(json['server_time'] as String),
  notices: (json['notices'] as List<dynamic>)
      .map((e) => NoticeDto.fromJson(e as Map<String, dynamic>))
      .toList(),
);

Map<String, dynamic> _$NoticeListResponseDtoToJson(
  _NoticeListResponseDto instance,
) => <String, dynamic>{
  'server_time': instance.serverTime.toIso8601String(),
  'notices': instance.notices.map((e) => e.toJson()).toList(),
};

_ReadStateResponseDto _$ReadStateResponseDtoFromJson(
  Map<String, dynamic> json,
) => _ReadStateResponseDto(
  id: json['id'] as String,
  isRead: json['is_read'] as bool,
);

Map<String, dynamic> _$ReadStateResponseDtoToJson(
  _ReadStateResponseDto instance,
) => <String, dynamic>{'id': instance.id, 'is_read': instance.isRead};

_ReadAllResponseDto _$ReadAllResponseDtoFromJson(Map<String, dynamic> json) =>
    _ReadAllResponseDto(updated: (json['updated'] as num).toInt());

Map<String, dynamic> _$ReadAllResponseDtoToJson(_ReadAllResponseDto instance) =>
    <String, dynamic>{'updated': instance.updated};
