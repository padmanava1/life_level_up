// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'grocery_provider.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

String _$groceryNotifierHash() => r'4b1b9e4a7da4884a103a26060107a8e5fecfb0cf';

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

abstract class _$GroceryNotifier
    extends BuildlessAutoDisposeAsyncNotifier<GroceryState> {
  late final String listType;

  FutureOr<GroceryState> build(
    String listType,
  );
}

/// See also [GroceryNotifier].
@ProviderFor(GroceryNotifier)
const groceryNotifierProvider = GroceryNotifierFamily();

/// See also [GroceryNotifier].
class GroceryNotifierFamily extends Family<AsyncValue<GroceryState>> {
  /// See also [GroceryNotifier].
  const GroceryNotifierFamily();

  /// See also [GroceryNotifier].
  GroceryNotifierProvider call(
    String listType,
  ) {
    return GroceryNotifierProvider(
      listType,
    );
  }

  @override
  GroceryNotifierProvider getProviderOverride(
    covariant GroceryNotifierProvider provider,
  ) {
    return call(
      provider.listType,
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
  String? get name => r'groceryNotifierProvider';
}

/// See also [GroceryNotifier].
class GroceryNotifierProvider extends AutoDisposeAsyncNotifierProviderImpl<
    GroceryNotifier, GroceryState> {
  /// See also [GroceryNotifier].
  GroceryNotifierProvider(
    String listType,
  ) : this._internal(
          () => GroceryNotifier()..listType = listType,
          from: groceryNotifierProvider,
          name: r'groceryNotifierProvider',
          debugGetCreateSourceHash:
              const bool.fromEnvironment('dart.vm.product')
                  ? null
                  : _$groceryNotifierHash,
          dependencies: GroceryNotifierFamily._dependencies,
          allTransitiveDependencies:
              GroceryNotifierFamily._allTransitiveDependencies,
          listType: listType,
        );

  GroceryNotifierProvider._internal(
    super._createNotifier, {
    required super.name,
    required super.dependencies,
    required super.allTransitiveDependencies,
    required super.debugGetCreateSourceHash,
    required super.from,
    required this.listType,
  }) : super.internal();

  final String listType;

  @override
  FutureOr<GroceryState> runNotifierBuild(
    covariant GroceryNotifier notifier,
  ) {
    return notifier.build(
      listType,
    );
  }

  @override
  Override overrideWith(GroceryNotifier Function() create) {
    return ProviderOverride(
      origin: this,
      override: GroceryNotifierProvider._internal(
        () => create()..listType = listType,
        from: from,
        name: null,
        dependencies: null,
        allTransitiveDependencies: null,
        debugGetCreateSourceHash: null,
        listType: listType,
      ),
    );
  }

  @override
  AutoDisposeAsyncNotifierProviderElement<GroceryNotifier, GroceryState>
      createElement() {
    return _GroceryNotifierProviderElement(this);
  }

  @override
  bool operator ==(Object other) {
    return other is GroceryNotifierProvider && other.listType == listType;
  }

  @override
  int get hashCode {
    var hash = _SystemHash.combine(0, runtimeType.hashCode);
    hash = _SystemHash.combine(hash, listType.hashCode);

    return _SystemHash.finish(hash);
  }
}

mixin GroceryNotifierRef on AutoDisposeAsyncNotifierProviderRef<GroceryState> {
  /// The parameter `listType` of this provider.
  String get listType;
}

class _GroceryNotifierProviderElement
    extends AutoDisposeAsyncNotifierProviderElement<GroceryNotifier,
        GroceryState> with GroceryNotifierRef {
  _GroceryNotifierProviderElement(super.provider);

  @override
  String get listType => (origin as GroceryNotifierProvider).listType;
}
// ignore_for_file: type=lint
// ignore_for_file: subtype_of_sealed_class, invalid_use_of_internal_member, invalid_use_of_visible_for_testing_member
