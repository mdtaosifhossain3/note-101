import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/presentation/widgets/notice_skeleton_list.dart';

import '../../../helpers/fake_notice_repository.dart';
import '../../../helpers/pump_app.dart';

void main() {
  late FakeNoticeRepository repository;

  setUp(() {
    repository = FakeNoticeRepository([
      buildNotice('a'),
      buildNotice('b', attachmentUrl: Uri.parse('https://example.com/x.pdf')),
      buildNotice('c', isRead: true),
    ]);
  });

  /// The unread badge is the only "count" pill in the header.
  Finder badge(String count) =>
      find.descendant(of: find.byType(AppBar), matching: find.text(count));

  testWidgets('shows skeletons for the whole 5 s load, then the notices', (
    tester,
  ) async {
    repository.fetchDelay = const Duration(seconds: 5);
    await pumpNoticeApp(tester, repository: repository);

    await tester.pump(const Duration(seconds: 4));
    expect(find.byType(NoticeSkeletonList), findsOneWidget);
    expect(find.text('Title a'), findsNothing);

    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.byType(NoticeSkeletonList), findsNothing);
    expect(find.text('Title a'), findsOneWidget);
    expect(badge('2'), findsOneWidget);
  });

  testWidgets('the screen title is a large, bold heading', (tester) async {
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    final title = find.text('Notices');
    final style = DefaultTextStyle.of(tester.element(title)).style;
    expect(style.fontSize, 26);
    expect(style.fontWeight, FontWeight.w700);
    expect(
      tester.getSemantics(title),
      matchesSemantics(label: 'Notices', isHeader: true),
    );
  });

  testWidgets('empty response -> "No notices yet"', (tester) async {
    repository.notices = [];
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text('No notices yet'), findsOneWidget);
    expect(find.text('Mark all read'), findsNothing);
  });

  testWidgets('error state offers Retry, which recovers', (tester) async {
    repository.failNextFetch = true;
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    expect(find.text("Couldn't load notices"), findsOneWidget);
    expect(find.text('Check your connection and try again.'), findsOneWidget);

    await tester.tap(find.text('Retry'));
    await tester.pumpAndSettle();
    expect(find.text('Title a'), findsOneWidget);
  });

  testWidgets('tap opens the notice in place and the badge counts down', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();
    expect(find.text('Body of a'), findsNothing);

    await tester.tap(find.text('Title a'));
    await tester.pump(); // Optimistic: before the save settles.
    expect(badge('1'), findsOneWidget);

    await tester.pumpAndSettle();
    expect(find.text('Body of a'), findsOneWidget);
    expect(repository.saveCalls, ['read:a']);
  });

  testWidgets('a failed save rolls back and offers Retry in a snackbar', (
    tester,
  ) async {
    repository.failNextSave = true;
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Title a'));
    await tester.pumpAndSettle();

    expect(badge('2'), findsOneWidget, reason: 'unread again');
    expect(find.text("Couldn't mark as read"), findsOneWidget);

    await tester.tap(find.text('RETRY'));
    await tester.pumpAndSettle();
    expect(badge('1'), findsOneWidget);
  });

  testWidgets('Mark all read clears the badge', (tester) async {
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Mark all read'));
    await tester.pumpAndSettle();
    expect(badge('2'), findsNothing);
    expect(find.text('All notices marked as read'), findsOneWidget);
  });

  testWidgets('Unread filter with nothing unread -> all caught up', (
    tester,
  ) async {
    repository.notices = [buildNotice('r', isRead: true)];
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.widgetWithText(ChoiceChip, 'Unread'));
    await tester.pumpAndSettle();
    expect(find.text("You're all caught up"), findsOneWidget);
  });

  testWidgets('attachment chip shows the file name when opened', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.text('Title b'));
    await tester.pumpAndSettle();
    expect(find.text('x.pdf'), findsOneWidget);
  });

  testWidgets('settings sheet switches language and theme live', (
    tester,
  ) async {
    await pumpNoticeApp(tester, repository: repository);
    await tester.pumpAndSettle();

    await tester.tap(find.byTooltip('Settings'));
    await tester.pumpAndSettle();
    expect(find.text('Language'), findsOneWidget);

    await tester.tap(find.text('বাংলা'));
    await tester.pumpAndSettle();
    expect(find.text('নোটিশ'), findsOneWidget, reason: 'screen behind');
    expect(find.text('ভাষা'), findsOneWidget, reason: 'sheet re-renders');

    await tester.tap(find.text('ডার্ক'));
    await tester.pumpAndSettle();
    final app = tester.widget<MaterialApp>(find.byType(MaterialApp));
    expect(app.themeMode, ThemeMode.dark);
  });

  testWidgets('renders in Bangla with Bangla digits', (tester) async {
    await pumpNoticeApp(
      tester,
      repository: repository,
      locale: const Locale('bn'),
    );
    await tester.pumpAndSettle();

    expect(find.text('নোটিশ'), findsOneWidget);
    expect(find.text('শিরোনাম a'), findsOneWidget);
    expect(badge('২'), findsOneWidget);
  });
}
