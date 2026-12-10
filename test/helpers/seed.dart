import 'dart:convert';

/// A small, deterministic seed in the same shape as assets/mock/notices.json.
/// Anchor (server_time) is 2026-01-15 12:00 UTC.
final testSeedJson = jsonEncode({
  'server_time': '2026-01-15T12:00:00Z',
  'notices': [
    {
      'id': 'n_001',
      'category': 'classes',
      'title_en': 'Class rescheduled',
      'title_bn': 'ক্লাসের সময় পরিবর্তন',
      'body_en': "Tomorrow's Math class moves from 4 PM to 5 PM.",
      'body_bn': 'আগামীকালের গণিত ক্লাস বিকাল ৪টার বদলে ৫টায় হবে।',
      'published_at': '2026-01-15T10:00:00Z',
      'is_read': false,
    },
    {
      'id': 'n_002',
      'category': 'general',
      'title_en': 'Holiday notice',
      'title_bn': 'ছুটির বিজ্ঞপ্তি',
      'body_en': 'Classes will be off on Monday for the national holiday.',
      'body_bn': 'জাতীয় ছুটির কারণে সোমবার ক্লাস বন্ধ থাকবে।',
      'published_at': '2026-01-12T09:00:00Z',
      'is_read': true,
    },
    {
      'id': 'n_003',
      'category': 'exams',
      'title_en': 'Exam reminder',
      'title_bn': 'পরীক্ষার অনুস্মারক',
      'body_en': 'Model Test 2 starts tomorrow at 10 AM.',
      'body_bn': 'মডেল টেস্ট ২ আগামীকাল সকাল ১০টায় শুরু হবে।',
      'published_at': '2026-01-14T09:00:00Z',
      'is_read': false,
      'attachment_url': 'https://example.com/routine.pdf',
    },
  ],
});
