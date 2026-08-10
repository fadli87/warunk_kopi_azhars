// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'menu_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning

@ProviderFor(categories)
final categoriesProvider = CategoriesProvider._();

final class CategoriesProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MenuCategory>>,
          List<MenuCategory>,
          FutureOr<List<MenuCategory>>
        >
    with
        $FutureModifier<List<MenuCategory>>,
        $FutureProvider<List<MenuCategory>> {
  CategoriesProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'categoriesProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$categoriesHash();

  @$internal
  @override
  $FutureProviderElement<List<MenuCategory>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MenuCategory>> create(Ref ref) {
    return categories(ref);
  }
}

String _$categoriesHash() => r'db1db14820b98af79e4f73e33a02bbfae55bb113';

@ProviderFor(menuItems)
final menuItemsProvider = MenuItemsProvider._();

final class MenuItemsProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MenuItem>>,
          List<MenuItem>,
          FutureOr<List<MenuItem>>
        >
    with $FutureModifier<List<MenuItem>>, $FutureProvider<List<MenuItem>> {
  MenuItemsProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'menuItemsProvider',
        isAutoDispose: true,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$menuItemsHash();

  @$internal
  @override
  $FutureProviderElement<List<MenuItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MenuItem>> create(Ref ref) {
    return menuItems(ref);
  }
}

String _$menuItemsHash() => r'cda5355a8dd0344cf2cf0f919795c1a8b879a9bd';

@ProviderFor(menuItemsByCategory)
final menuItemsByCategoryProvider = MenuItemsByCategoryFamily._();

final class MenuItemsByCategoryProvider
    extends
        $FunctionalProvider<
          AsyncValue<List<MenuItem>>,
          List<MenuItem>,
          FutureOr<List<MenuItem>>
        >
    with $FutureModifier<List<MenuItem>>, $FutureProvider<List<MenuItem>> {
  MenuItemsByCategoryProvider._({
    required MenuItemsByCategoryFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'menuItemsByCategoryProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$menuItemsByCategoryHash();

  @override
  String toString() {
    return r'menuItemsByCategoryProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  $FutureProviderElement<List<MenuItem>> $createElement(
    $ProviderPointer pointer,
  ) => $FutureProviderElement(pointer);

  @override
  FutureOr<List<MenuItem>> create(Ref ref) {
    final argument = this.argument as String;
    return menuItemsByCategory(ref, argument);
  }

  @override
  bool operator ==(Object other) {
    return other is MenuItemsByCategoryProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$menuItemsByCategoryHash() =>
    r'3260578a10222a5a22bc34d4d99f0d7c6bc784e9';

final class MenuItemsByCategoryFamily extends $Family
    with $FunctionalFamilyOverride<FutureOr<List<MenuItem>>, String> {
  MenuItemsByCategoryFamily._()
    : super(
        retry: null,
        name: r'menuItemsByCategoryProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  MenuItemsByCategoryProvider call(String categoryId) =>
      MenuItemsByCategoryProvider._(argument: categoryId, from: this);

  @override
  String toString() => r'menuItemsByCategoryProvider';
}
