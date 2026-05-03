// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'stats_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$statsNotifierHash() => r'9566bc126c4e8537453ebce94e793eaf9be35289';

/// Copied from Dart SDK
class _SystemHash {
  _SystemHash._();

  static int combine(int hash, int value) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + value);
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x0007ffff & hash) << 10));
    return hash ^ (hash >> 6);
  }

  static int finish(int hash) {
    // ignore: parameter_assignments
    hash = 0x1fffffff & (hash + ((0x03ffffff & hash) << 3));
    // ignore: parameter_assignments
    hash = hash ^ (hash >> 11);
    return 0x1fffffff & (hash + ((0x00003fff & hash) << 15));
  }
}

abstract class _$StatsNotifier
    extends BuildlessAutoDisposeAsyncNotifier<StatsState> {
  late final bool isThirtyDay;

  FutureOr<StatsState> build({
    required bool isThirtyDay,
  });
}

/// See also [StatsNotifier].
@ProviderFor(StatsNotifier)
const statsNotifierProvider = StatsNotifierFamily();

/// See also [StatsNotifier].
class StatsNotifierFamily extends Family<AsyncValue<StatsState>> {
  /// See also [StatsNotifier].
  const StatsNotifierFamily();

  /// See also [StatsNotifier].
  StatsNotifierProvider call({
    required bool isThirtyDay,
  }) {
    return StatsNotifierProvider(
      isThirtyDay: isThirtyDay,
    );
  }

  @override
  StatsNotifierProvider getProviderOverride(
    covariant StatsNotifierProvider provider,
  ) {
    return call(
      isThirtyDay: provider.isThirtyDay,
    );
  }

  static const Iterable<ProviderOrFamily>? _dependencies = null;

  @override
  Iterable<ProviderOrFamily>? get dependencies => _dependencies;

  static const Iterable<ProviderOrFamily>? _allTransitiveDependencies = null;

  @override
  Iterable<ProviderOrFamily>? get allTransitiveDependencies =>
      _allTransitiveDependencies;

  @override
  String? get name => r'statsNotifierProvider';
}

/// See also [StatsNotifier].
class StatsNotifierProvider
    extends AutoDisposeAsyncNotifierProviderImpl<StatsNotifier, StatsState> {
  /// See also [StatsNotifier].
  StatsNotifierProvider({
    required bool isThirtyDay,
  }) : this._internal(
          () => StatsNotifier()..isThirtyDay = isThirtyDay,
          from: statsNotifierProvider,
          name: r'statsNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$statsNotifierHash,
          dependencies: StatsNotifierFamily._dependencies,
          allTransitiveDependencies:
              StatsNotifierFamily._allTransitiveDependencies,
          isThirtyDay: isThirtyDay,
        );

  StatsNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.isThirtyDay,
  }) : super.internal();

  final bool isThirtyDay;

  @override
  FutureOr<StatsState> runNotifierBuild(
    covariant StatsNotifier notifier,
  ) {
    return notifier.build(
      isThirtyDay: isThirtyDay,
    );
  }

  @override
  Override overrideWith(StatsNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: StatsNotifierProvider._internal(
        () => create()..isThirtyDay = isThirtyDay,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        isThirtyDay: isThirtyDay,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<StatsNotifier, StatsState>
      createElement() {
    return _StatsNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is StatsNotifierProvider && other.isThirtyDay == isThirtyDay;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, isThirtyDay.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin StatsNotifierRef on AutoDisposeAsyncNotifierProviderRef<StatsState> {
  /// The parameter `isThirtyDay` of this provider.
  bool get isThirtyDay;
}

class _StatsNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<StatsNotifier, StatsState>
    with StatsNotifierRef {
  _StatsNotifierProviderElement(super.provider);

  @override
  bool get isThirtyDay => (origin as StatsNotifierProvider).isThirtyDay;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
