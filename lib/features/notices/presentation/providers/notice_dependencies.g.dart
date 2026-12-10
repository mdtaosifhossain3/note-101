// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notice_dependencies.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The repository as presentation sees it: an abstract [NoticeRepository].
///
/// It is deliberately unimplemented here. The composition root
/// (`app/bootstrap.dart`) overrides it with the data layer's implementation,
/// and tests override it with a fake. That is how "screens never import the
/// data layer" holds while everything stays injectable.

@ProviderFor(noticeRepository)
final noticeRepositoryProvider = NoticeRepositoryProvider._();

/// The repository as presentation sees it: an abstract [NoticeRepository].
///
/// It is deliberately unimplemented here. The composition root
/// (`app/bootstrap.dart`) overrides it with the data layer's implementation,
/// and tests override it with a fake. That is how "screens never import the
/// data layer" holds while everything stays injectable.

final class NoticeRepositoryProvider
    extends
        $FunctionalProvider<
          NoticeRepository,
          NoticeRepository,
          NoticeRepository
        >
    with $Provider<NoticeRepository> {
  /// The repository as presentation sees it: an abstract [NoticeRepository].
  ///
  /// It is deliberately unimplemented here. The composition root
  /// (`app/bootstrap.dart`) overrides it with the data layer's implementation,
  /// and tests override it with a fake. That is how "screens never import the
  /// data layer" holds while everything stays injectable.
  NoticeRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticeRepository> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  NoticeRepository create(Ref ref) {
    return noticeRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeRepository>(value),
    );
  }
}

String _$noticeRepositoryHash() => r'd05e9af01ea4eb73ef628e91990b68111747bcd1';

@ProviderFor(getNotices)
final getNoticesProvider = GetNoticesProvider._();

final class GetNoticesProvider
    extends $FunctionalProvider<GetNotices, GetNotices, GetNotices>
    with $Provider<GetNotices> {
  GetNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'getNoticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$getNoticesHash();

  @$internal
  @override
  $ProviderElement<GetNotices> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  GetNotices create(Ref ref) {
    return getNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(GetNotices value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<GetNotices>(value),
    );
  }
}

String _$getNoticesHash() => r'653cd4c85b28c1e1630ba2ad64d3c4f3e367f9fa';

@ProviderFor(setNoticeReadState)
final setNoticeReadStateProvider = SetNoticeReadStateProvider._();

final class SetNoticeReadStateProvider
    extends
        $FunctionalProvider<
          SetNoticeReadState,
          SetNoticeReadState,
          SetNoticeReadState
        >
    with $Provider<SetNoticeReadState> {
  SetNoticeReadStateProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'setNoticeReadStateProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$setNoticeReadStateHash();

  @$internal
  @override
  $ProviderElement<SetNoticeReadState> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  SetNoticeReadState create(Ref ref) {
    return setNoticeReadState(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(SetNoticeReadState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<SetNoticeReadState>(value),
    );
  }
}

String _$setNoticeReadStateHash() =>
    r'4b6c4093014fa6c7292b3a01218aec483f00c553';

@ProviderFor(markAllNoticesRead)
final markAllNoticesReadProvider = MarkAllNoticesReadProvider._();

final class MarkAllNoticesReadProvider
    extends
        $FunctionalProvider<
          MarkAllNoticesRead,
          MarkAllNoticesRead,
          MarkAllNoticesRead
        >
    with $Provider<MarkAllNoticesRead> {
  MarkAllNoticesReadProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'markAllNoticesReadProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$markAllNoticesReadHash();

  @$internal
  @override
  $ProviderElement<MarkAllNoticesRead> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  MarkAllNoticesRead create(Ref ref) {
    return markAllNoticesRead(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(MarkAllNoticesRead value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<MarkAllNoticesRead>(value),
    );
  }
}

String _$markAllNoticesReadHash() =>
    r'f1107d9e6c5a3324e9db9d169f622b4b42f860c7';
