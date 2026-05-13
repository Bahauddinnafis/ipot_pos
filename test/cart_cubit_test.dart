import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_pos/features/customer_ordering/domain/entities/cart_entities.dart';
import 'package:ipot_pos/features/customer_ordering/domain/entities/menu_entities.dart';
import 'package:ipot_pos/features/customer_ordering/presentation/cubits/cart_cubit.dart';

void main() {
  test('cart subtotal includes customization modifiers', () {
    final cubit = CartCubit();
    const menuItem = MenuItem(
      id: 1,
      name: 'Edamame',
      description: 'Steamed soybeans',
      price: 5.99,
      categoryId: 1,
      imageUrl: null,
      customizationGroups: <CustomizationGroup>[],
    );

    cubit.addItem(menuItem, const <SelectedCustomization>[
      SelectedCustomization(
        optionId: 2,
        name: 'Truffle Salt',
        quantity: 1,
        priceModifier: 1.5,
      ),
    ]);

    expect(cubit.state.totalQuantity, 1);
    expect(cubit.state.subtotal, closeTo(7.49, 0.001));
  });

  test('cart merges same item and same customization signature', () {
    final cubit = CartCubit();
    const menuItem = MenuItem(
      id: 1,
      name: 'Edamame',
      description: 'Steamed soybeans',
      price: 5.99,
      categoryId: 1,
      imageUrl: null,
      customizationGroups: <CustomizationGroup>[],
    );

    const customizations = <SelectedCustomization>[
      SelectedCustomization(
        optionId: 1,
        name: 'Sea Salt',
        quantity: 1,
        priceModifier: 0,
      ),
    ];

    cubit.addItem(menuItem, customizations);
    cubit.addItem(menuItem, customizations);

    expect(cubit.state.items, hasLength(1));
    expect(cubit.state.items.first.quantity, 2);
  });
}