import 'menu_entities.dart';

class SelectedCustomization {
  const SelectedCustomization({
    required this.optionId,
    required this.name,
    required this.quantity,
    required this.priceModifier,
  });

  final int optionId;
  final String name;
  final int quantity;
  final double priceModifier;

  double get totalModifier => priceModifier * quantity;
}

class CartLineItem {
  const CartLineItem({
    required this.id,
    required this.menuItem,
    required this.quantity,
    required this.customizations,
  });

  final String id;
  final MenuItem menuItem;
  final int quantity;
  final List<SelectedCustomization> customizations;

  double get unitPrice {
    final customizationCost = customizations.fold<double>(
      0,
      (sum, item) => sum + item.totalModifier,
    );
    return menuItem.price + customizationCost;
  }

  double get totalPrice => unitPrice * quantity;

  CartLineItem copyWith({
    int? quantity,
    List<SelectedCustomization>? customizations,
  }) {
    return CartLineItem(
      id: id,
      menuItem: menuItem,
      quantity: quantity ?? this.quantity,
      customizations: customizations ?? this.customizations,
    );
  }
}