import 'package:flutter_test/flutter_test.dart';
import 'package:notice_board/features/notices/data/datasources/notice_read_state_store.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  setUp(() => SharedPreferences.setMockInitialValues({}));

  Future<SharedPrefsNoticeReadStateStore> createStore() async =>
      SharedPrefsNoticeReadStateStore(await SharedPreferences.getInstance());

  test('starts empty', () async {
    expect((await createStore()).readFlags(), isEmpty);
  });

  test('saves and merges flags', () async {
    final store = await createStore();
    await store.saveFlags({'n_001': true});
    await store.saveFlags({'n_002': false});
    expect(store.readFlags(), {'n_001': true, 'n_002': false});
  });

  test('flags survive an "app restart" (a new store instance)', () async {
    await (await createStore()).saveFlags({'n_001': true});
    final reopened = await createStore();
    expect(reopened.readFlags(), {'n_001': true});
  });

  test('ignores corrupted data instead of crashing', () async {
    SharedPreferences.setMockInitialValues({
      SharedPrefsNoticeReadStateStore.storageKey: 'not json',
    });
    expect((await createStore()).readFlags(), isEmpty);
  });
}
