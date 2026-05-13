class Restaurant {
  const Restaurant({
    required this.id,
    required this.name,
    required this.tableId,
  });

  final String id;
  final String name;
  final String tableId;

  factory Restaurant.fromJson(Map<String, dynamic> json) {
    return Restaurant(
      id: json['id'].toString(),
      name: json['name'] as String,
      tableId: json['table_id'] as String,
    );
  }
}

class Category {
  const Category({
    required this.id,
    required this.name,
    required this.sortOrder,
  });

  final int id;
  final String name;
  final int sortOrder;

  factory Category.fromJson(Map<String, dynamic> json) {
    return Category(
      id: json['id'] as int,
      name: json['name'] as String,
      sortOrder: json['sort_order'] as int,
    );
  }
}

class CustomizationOption {
  const CustomizationOption({
    required this.id,
    required this.name,
    required this.priceModifier,
  });

  final int id;
  final String name;
  final double priceModifier;

  factory CustomizationOption.fromJson(Map<String, dynamic> json) {
    return CustomizationOption(
      id: json['id'] as int,
      name: json['name'] as String,
      priceModifier: (json['price_modifier'] as num).toDouble(),
    );
  }
}

class CustomizationGroup {
  const CustomizationGroup({
    required this.id,
    required this.name,
    required this.required,
    required this.maxSelections,
    required this.options,
  });

  final int id;
  final String name;
  final bool required;
  final int maxSelections;
  final List<CustomizationOption> options;

  factory CustomizationGroup.fromJson(Map<String, dynamic> json) {
    return CustomizationGroup(
      id: json['id'] as int,
      name: json['name'] as String,
      required: json['required'] as bool,
      maxSelections: json['max_selections'] as int,
      options: (json['options'] as List<dynamic>).map((dynamic option) {
        return CustomizationOption.fromJson(option as Map<String, dynamic>);
      }).toList(),
    );
  }
}

class MenuItem {
  const MenuItem({
    required this.id,
    required this.name,
    required this.description,
    required this.price,
    required this.categoryId,
    required this.imageUrl,
    required this.customizationGroups,
  });

  final int id;
  final String name;
  final String description;
  final double price;
  final int categoryId;
  final String? imageUrl;
  final List<CustomizationGroup> customizationGroups;

  factory MenuItem.fromJson(Map<String, dynamic> json) {
    return MenuItem(
      id: json['id'] as int,
      name: json['name'] as String,
      description: json['description'] as String,
      price: (json['price'] as num).toDouble(),
      categoryId: json['category_id'] as int,
      imageUrl: json['image_url'] as String?,
      customizationGroups: (json['customization_groups'] as List<dynamic>).map((
        dynamic group,
      ) {
        return CustomizationGroup.fromJson(group as Map<String, dynamic>);
      }).toList(),
    );
  }
}

class MenuData {
  const MenuData({
    required this.restaurant,
    required this.categories,
    required this.items,
  });

  final Restaurant restaurant;
  final List<Category> categories;
  final List<MenuItem> items;

  factory MenuData.fromJson(Map<String, dynamic> json) {
    return MenuData(
      restaurant: Restaurant.fromJson(
        json['restaurant'] as Map<String, dynamic>,
      ),
      categories: (json['categories'] as List<dynamic>).map((dynamic category) {
        return Category.fromJson(category as Map<String, dynamic>);
      }).toList(),
      items: (json['items'] as List<dynamic>).map((dynamic item) {
        return MenuItem.fromJson(item as Map<String, dynamic>);
      }).toList(),
    );
  }
}