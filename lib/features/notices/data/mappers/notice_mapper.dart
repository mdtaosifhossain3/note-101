import '../../domain/entities/localized_text.dart';
import '../../domain/entities/notice.dart';
import '../../domain/entities/notice_category.dart';
import '../dto/notice_dto.dart';

/// DTO -> domain mapping. The only place that knows both shapes, so the API
/// can change without touching the domain or the UI.
extension NoticeDtoMapper on NoticeDto {
  Notice toDomain() => Notice(
    id: id,
    category: NoticeCategory.fromKey(category),
    title: LocalizedText(en: titleEn, bn: titleBn),
    body: LocalizedText(en: bodyEn, bn: bodyBn),
    publishedAt: publishedAt,
    isRead: isRead,
    attachmentUrl: attachmentUrl == null ? null : Uri.tryParse(attachmentUrl!),
  );
}
