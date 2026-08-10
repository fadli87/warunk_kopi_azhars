class MenuCategory {
  final String id;
  final String outletId;
  final String name;
  final int sortOrder;
  final bool isActive;

  MenuCategory({
    required this.id,
    required this.outletId,
    required this.name,
    this.sortOrder = 0,
    this.isActive = true,
  });

  factory MenuCategory.fromJson(Map<String, dynamic> json) {
    return MenuCategory(
      id: json['id'] as String,
      outletId: json['outlet_id'] as String,
      name: json['name'] as String,
      sortOrder: json['sort_order'] as int? ?? 0,
      isActive: json['is_active'] as bool? ?? true,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outlet_id': outletId,
      'name': name,
      'sort_order': sortOrder,
      'is_active': isActive,
    };
  }
}

class MenuItem {
  final String id;
  final String outletId;
  final String? categoryId;
  final String name;
  final String? description;
  final double basePrice;
  final String? imageUrl;
  final bool isAvailable;
  final int sortOrder;
  final DateTime createdAt;
  final DateTime updatedAt;

  // Relasi nested
  final MenuCategory? category;
  final List<VariantGroup>? variantGroups;

  MenuItem({
    required this.id,
    required this.outletId,
    this.categoryId,
    required this.name,
    this.description,
    required this.basePrice,
    this.imageUrl,
    this.isAvailable = true,
    this.sortOrder = 0,
    required this.createdAt,
    required this.updatedAt,
    this.category,
    this.variantGroups,
  });

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as String,
      outletId: json['outlet_id'] as String,
      categoryId: json['category_id'] as String?,
      name: json['name'] as String,
      description: json['description'] as String?,
      basePrice: (json['base_price'] as num).toDouble(),
      imageUrl: json['image_url'] as String?,
      isAvailable: json['is_available'] as bool? ?? true,
      sortOrder: json['sort_order'] as int? ?? 0,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
      category: json['category'] != null ? MenuCategory.fromJson(json['category']) : null,
      variantGroups: json['variant_groups'] != null
          ? (json['variant_groups'] as List).map((e) => VariantGroup.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'outlet_id': outletId,
      'category_id': categoryId,
      'name': name,
      'description': description,
      'base_price': basePrice,
      'image_url': imageUrl,
      'is_available': isAvailable,
      'sort_order': sortOrder,
      'created_at': createdAt.toIso8601String(),
      'updated_at': updatedAt.toIso8601String(),
    };
  }
}

class VariantGroup {
  final String id;
  final String menuItemId;
  final String name;
  final bool isRequired;
  final bool allowMultiple;
  final int sortOrder;
  final List<VariantOption>? options;

  VariantGroup({
    required this.id,
    required this.menuItemId,
    required this.name,
    this.isRequired = true,
    this.allowMultiple = false,
    this.sortOrder = 0,
    this.options,
  });

  factory VariantGroup.fromJson(Map<String, dynamic> json) {
    return VariantGroup(
      id: json['id'] as String,
      menuItemId: json['menu_item_id'] as String,
      name: json['name'] as String,
      isRequired: json['is_required'] as bool? ?? true,
      allowMultiple: json['allow_multiple'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
      options: json['options'] != null
          ? (json['options'] as List).map((e) => VariantOption.fromJson(e)).toList()
          : null,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'menu_item_id': menuItemId,
      'name': name,
      'is_required': isRequired,
      'allow_multiple': allowMultiple,
      'sort_order': sortOrder,
    };
  }
}

class VariantOption {
  final String id;
  final String variantGroupId;
  final String name;
  final double priceDelta;
  final bool isDefault;
  final int sortOrder;

  VariantOption({
    required this.id,
    required this.variantGroupId,
    required this.name,
    this.priceDelta = 0,
    this.isDefault = false,
    this.sortOrder = 0,
  });

  factory VariantOption.fromJson(Map<String, dynamic> json) {
    return VariantOption(
      id: json['id'] as String,
      variantGroupId: json['variant_group_id'] as String,
      name: json['name'] as String,
      priceDelta: (json['price_delta'] as num?)?.toDouble() ?? 0,
      isDefault: json['is_default'] as bool? ?? false,
      sortOrder: json['sort_order'] as int? ?? 0,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'variant_group_id': variantGroupId,
      'name': name,
      'price_delta': priceDelta,
      'is_default': isDefault,
      'sort_order': sortOrder,
    };
  }
}
