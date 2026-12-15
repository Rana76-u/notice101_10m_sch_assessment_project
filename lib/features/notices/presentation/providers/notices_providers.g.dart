// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'notices_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(noticesRepository)
final noticesRepositoryProvider = NoticesRepositoryProvider._();

final class NoticesRepositoryProvider
    extends
        $FunctionalProvider<
          NoticesRepository,
          NoticesRepository,
          NoticesRepository
        >
    with $Provider<NoticesRepository> {
  NoticesRepositoryProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesRepositoryProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesRepositoryHash();

  @$internal
  @override
  $ProviderElement<NoticesRepository> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  NoticesRepository create(Ref ref) {
    return noticesRepository(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesRepository value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesRepository>(value),
    );
  }
}

String _$noticesRepositoryHash() => r'75ca9ed56d2f32d842f76e64125e2911430eada6';

@ProviderFor(NoticesController)
final noticesControllerProvider = NoticesControllerProvider._();

final class NoticesControllerProvider
    extends $AsyncNotifierProvider<NoticesController, NoticesData> {
  NoticesControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: noRetry,
        name: r'noticesControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesControllerHash();

  @$internal
  @override
  NoticesController create() => NoticesController();
}

String _$noticesControllerHash() => r'f1b922d34aba9dba62d0feb86385c5ebba4d3ba7';

abstract class _$NoticesController extends $AsyncNotifier<NoticesData> {
  FutureOr<NoticesData> build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<AsyncValue<NoticesData>, NoticesData>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<AsyncValue<NoticesData>, NoticesData>,
              AsyncValue<NoticesData>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(NoticeFilterController)
final noticeFilterControllerProvider = NoticeFilterControllerProvider._();

final class NoticeFilterControllerProvider
    extends $NotifierProvider<NoticeFilterController, NoticeFilter> {
  NoticeFilterControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticeFilterControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticeFilterControllerHash();

  @$internal
  @override
  NoticeFilterController create() => NoticeFilterController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticeFilter value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticeFilter>(value),
    );
  }
}

String _$noticeFilterControllerHash() =>
    r'04936907d35705496673d73f46c4b4ba46a9c9aa';

abstract class _$NoticeFilterController extends $Notifier<NoticeFilter> {
  NoticeFilter build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticeFilter, NoticeFilter>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticeFilter, NoticeFilter>,
              NoticeFilter,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(ExpandedNoticeController)
final expandedNoticeControllerProvider = ExpandedNoticeControllerProvider._();

final class ExpandedNoticeControllerProvider
    extends $NotifierProvider<ExpandedNoticeController, String?> {
  ExpandedNoticeControllerProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'expandedNoticeControllerProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$expandedNoticeControllerHash();

  @$internal
  @override
  ExpandedNoticeController create() => ExpandedNoticeController();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(String? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<String?>(value),
    );
  }
}

String _$expandedNoticeControllerHash() =>
    r'589739f01f433b8885649c21a311a3881927e45b';

abstract class _$ExpandedNoticeController extends $Notifier<String?> {
  String? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<String?, String?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<String?, String?>,
              String?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}

@ProviderFor(unreadCount)
final unreadCountProvider = UnreadCountProvider._();

final class UnreadCountProvider extends $FunctionalProvider<int, int, int>
    with $Provider<int> {
  UnreadCountProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'unreadCountProvider',
        isAutoDispose: false,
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

String _$unreadCountHash() => r'821bab077ca30b1aa311e68da9c3fffc2c91ad9e';

@ProviderFor(visibleNotices)
final visibleNoticesProvider = VisibleNoticesProvider._();

final class VisibleNoticesProvider
    extends $FunctionalProvider<List<Notice>, List<Notice>, List<Notice>>
    with $Provider<List<Notice>> {
  VisibleNoticesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'visibleNoticesProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$visibleNoticesHash();

  @$internal
  @override
  $ProviderElement<List<Notice>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Notice> create(Ref ref) {
    return visibleNotices(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Notice> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Notice>>(value),
    );
  }
}

String _$visibleNoticesHash() => r'aafef31b77275f7d9704b07e26587a9dcaf0619b';

@ProviderFor(NoticesEffects)
final noticesEffectsProvider = NoticesEffectsProvider._();

final class NoticesEffectsProvider
    extends $NotifierProvider<NoticesEffects, NoticesEffect?> {
  NoticesEffectsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'noticesEffectsProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$noticesEffectsHash();

  @$internal
  @override
  NoticesEffects create() => NoticesEffects();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(NoticesEffect? value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<NoticesEffect?>(value),
    );
  }
}

String _$noticesEffectsHash() => r'64b76c539660145edf6d1496d03ce95880e59f44';

abstract class _$NoticesEffects extends $Notifier<NoticesEffect?> {
  NoticesEffect? build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<NoticesEffect?, NoticesEffect?>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<NoticesEffect?, NoticesEffect?>,
              NoticesEffect?,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
