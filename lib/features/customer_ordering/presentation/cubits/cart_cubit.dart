import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/cart_entities.dart';
import '../../domain/entities/menu_entities.dart';

class CartState {
  const CartState({this.items = const <CartLineItem>[]});

  final List<CartLineItem> items;

  int get totalQuantity =>
      items.fold<int>(0, (sum, item) => sum + item.quantity);

  double get subtotal =>
      items.fold<double>(0, (sum, item) => sum + item.totalPrice);

  CartState copyWith({List<CartLineItem>? items}) {
    return CartState(items: items ?? this.items);
  }
}

class CartCubit extends Cubit<CartState> {
  CartCubit() : super(const CartState());

  void addItem(MenuItem menuItem, List<SelectedCustomization> customizations) {
    final signature = _signature(menuItem.id, customizations);
    final existingIndex = state.items.indexWhere(
      (item) => _signature(item.menuItem.id, item.customizations) == signature,
    );

    if (existingIndex == -1) {
      emit(
        state.copyWith(
          items: <CartLineItem>[
            ...state.items,
            CartLineItem(
              id: DateTime.now().microsecondsSinceEpoch.toString(),
              menuItem: menuItem,
              quantity: 1,
              customizations: customizations,
            ),
          ],
        ),
      );
      return;
    }

    final updatedItems = [...state.items];
    updatedItems[existingIndex] = updatedItems[existingIndex].copyWith(
      quantity: updatedItems[existingIndex].quantity + 1,
    );
    emit(state.copyWith(items: updatedItems));
  }

  void increase(String id) {
    final updatedItems = state.items
        .map(
          (item) =>
              item.id == id ? item.copyWith(quantity: item.quantity + 1) : item,
        )
        .toList(growable: false);
    emit(state.copyWith(items: updatedItems));
  }

  void decrease(String id) {
    final updatedItems = <CartLineItem>[];
    for (final item in state.items) {
      if (item.id != id) {
        updatedItems.add(item);
        continue;
      }

      final nextQuantity = item.quantity - 1;
      if (nextQuantity > 0) {
        updatedItems.add(item.copyWith(quantity: nextQuantity));
      }
    }
    emit(state.copyWith(items: updatedItems));
  }

  void remove(String id) {
    emit(
      state.copyWith(
        items: state.items
            .where((item) => item.id != id)
            .toList(growable: false),
      ),
    );
  }

  void clear() {
    emit(const CartState());
  }

  String _signature(
    int menuItemId,
    List<SelectedCustomization> customizations,
  ) {
    final customizationSignature = customizations
        .map(
          (customization) =>
              '${customization.optionId}:${customization.quantity}',
        )
        .join('|');
    return '$menuItemId#$customizationSignature';
  }
}