import 'cart_entities.dart';

enum OrderStatus { pending, confirmed, preparing, ready, served }

extension OrderStatusLabel on OrderStatus {
  String get label {
    switch (this) {
      case OrderStatus.pending:
        return 'Pending';
      case OrderStatus.confirmed:
        return 'Confirmed';
      case OrderStatus.preparing:
        return 'Preparing';
      case OrderStatus.ready:
        return 'Ready';
      case OrderStatus.served:
        return 'Served';
    }
  }
}

class OrderItemRequest {
  const OrderItemRequest({
    required this.menuItemId,
    required this.quantity,
    required this.customizations,
  });

  final int menuItemId;
  final int quantity;
  final List<OrderCustomizationRequest> customizations;

  Map<String, dynamic> toJson() {
    return {
      'menu_item_id': menuItemId,
      'quantity': quantity,
      'customizations': customizations.map((item) => item.toJson()).toList(),
    };
  }
}

class OrderCustomizationRequest {
  const OrderCustomizationRequest({
    required this.optionId,
    required this.quantity,
  });

  final int optionId;
  final int quantity;

  Map<String, dynamic> toJson() {
    return {'option_id': optionId, 'quantity': quantity};
  }
}

class OrderRequest {
  const OrderRequest({
    required this.tableId,
    required this.items,
    required this.customerNote,
  });

  final String tableId;
  final List<OrderItemRequest> items;
  final String? customerNote;

  Map<String, dynamic> toJson() {
    return {
      'table_id': tableId,
      'items': items.map((item) => item.toJson()).toList(),
      'customer_note': customerNote,
    };
  }
}

class OrderReceipt {
  const OrderReceipt({
    required this.orderId,
    required this.status,
    this.estimatedMinutes,
  });

  final String orderId;
  final OrderStatus status;
  final int? estimatedMinutes;
}

class OrderStatusSnapshot {
  const OrderStatusSnapshot({
    required this.orderId,
    required this.status,
    required this.estimatedMinutes,
  });

  final String orderId;
  final OrderStatus status;
  final int? estimatedMinutes;
}

OrderRequest buildOrderRequest({
  required String tableId,
  required List<CartLineItem> items,
  required String? customerNote,
}) {
  return OrderRequest(
    tableId: tableId,
    customerNote: customerNote,
    items: items
        .map(
          (item) => OrderItemRequest(
            menuItemId: item.menuItem.id,
            quantity: item.quantity,
            customizations: item.customizations
                .map(
                  (customization) => OrderCustomizationRequest(
                    optionId: customization.optionId,
                    quantity: customization.quantity,
                  ),
                )
                .toList(),
          ),
        )
        .toList(),
  );
}