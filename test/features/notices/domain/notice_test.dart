import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/domain/entities/localized_text.dart';
import 'package:notice_board/features/notices/domain/entities/notice.dart';
import 'package:notice_board/features/notices/domain/entities/notice_category.dart';

void main() {
  group('LocalizedText', () {
    const text = LocalizedText(en: 'Holiday notice', bn: 'ছুটির বিজ্ঞপ্তি');

    test('resolves Bangla for the bn language code', () {
      expect(text.resolve('bn'), 'ছুটির বিজ্ঞপ্তি');
    });

    test('resolves English for en and any unknown language', () {
      expect(text.resolve('en'), 'Holiday notice');
      expect(text.resolve('fr'), 'Holiday notice');
    });

    test('falls back to English when the Bangla copy is missing', () {
      const partial = LocalizedText(en: 'Only English', bn: '');
      expect(partial.resolve('bn'), 'Only English');
    });
  });

  group('NoticeCategory.fromKey', () {
    test('parses known keys', () {
      expect(NoticeCategory.fromKey('exams'), NoticeCategory.exams);
      expect(NoticeCategory.fromKey('classes'), NoticeCategory.classes);
      expect(NoticeCategory.fromKey('general'), NoticeCategory.general);
    });

    test('falls back to general for unknown keys instead of crashing', () {
      expect(NoticeCategory.fromKey('sports'), NoticeCategory.general);
    });
  });

  group('Notice', () {
    final notice = Notice(
      id: 'n_001',
      category: NoticeCategory.classes,
      title: const LocalizedText(en: 'Class rescheduled', bn: 'ক্লাস'),
      body: const LocalizedText(en: 'Moves to 5 PM.', bn: '৫টায়'),
      publishedAt: DateTime.utc(2026, 1, 15, 11, 35),
      isRead: false,
    );

    test('withReadState returns a copy and keeps the original intact', () {
      final read = notice.withReadState(isRead: true);
      expect(read.isRead, isTrue);
      expect(notice.isRead, isFalse);
      expect(read.id, notice.id);
    });

    test('hasAttachment reflects attachmentUrl', () {
      expect(notice.hasAttachment, isFalse);
      final withLink = notice.copyWith(
        attachmentUrl: Uri.parse('https://example.com/a.pdf'),
      );
      expect(withLink.hasAttachment, isTrue);
    });

    test('is a value object: equal fields mean equal notices', () {
      expect(notice, notice.copyWith());
    });
  });
}
