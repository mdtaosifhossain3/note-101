// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_list_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Unread notices across the whole board (the badge). Recomputed instantly
/// on every optimistic change, so the badge counts down at once.

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

/// Unread notices across the whole board (the badge). Recomputed instantly
/// on every optimistic change, so the badge counts down at once.

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  /// Unread notices across the whole board (the badge). Recomputed instantly
  /// on every optimistic change, so the badge counts down at once.
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$unreadCountHash();

  @$internal
  @override
  $ProviderElement<int> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  int create(Ref ref) {
    return unreadCount(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(int value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<int>(value),
    );
  }
}

String _$unreadCountHash() => r'd8785fea621af4d3e956b62b91faa289a83e6d18';

/// The list as it should be rendered right now (filters applied).

@ProviderFor(noticeListView)
final noticeListViewProvider = NoticeListViewProvider._();

/// The list as it should be rendered right now (filters applied).

final class NoticeListViewProvider
    extends
        $FunctionalProvider<
          AsyncValue<NoticeListViewData>,
          AsyncValue<NoticeListViewData>,
          AsyncValue<NoticeListViewData>
        >
    with $Provider<AsyncValue<NoticeListViewData>> {
  /// The list as it should be rendered right now (filters applied).
  NoticeListViewProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeListViewProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeListViewHash();

  @$internal
  @override
  $ProviderElement<AsyncValue<NoticeListViewData>> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  AsyncValue<NoticeListViewData> create(Ref ref) {
    return noticeListView(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(AsyncValue<NoticeListViewData> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<AsyncValue<NoticeListViewData>>(
        value,
      ),
    );
  }
}

String _$noticeListViewHash() => r'f74bc6c121040d7e37959a670c480bfad9facd92';
