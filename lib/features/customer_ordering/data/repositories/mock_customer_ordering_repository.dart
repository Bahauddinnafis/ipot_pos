import 'dart:math';
import '../../domain/entities/menu_entities.dart';
import '../../domain/entities/order_entities.dart';
import '../../domain/repositories/customer_ordering_repository.dart';

class MockCustomerOrderingRepository implements CustomerOrderingRepository {
  MockCustomerOrderingRepository() : _random = Random(7);

  final Random _random;
  final Map<String, _StoredOrder> _orders = <String, _StoredOrder>{};

  static final Map<String, Map<String, dynamic>> _menuByTable =
      <String, Map<String, dynamic>>{
        'T001': _menuPayload('T001', 'Sushi Zen'),
        'T002': _menuPayload('T002', 'Kopi Senja'),
      };

  @override
  Future<MenuData> fetchMenu(String tableId) async {
    await Future<void>.delayed(const Duration(milliseconds: 700));
    final payload = _menuByTable[tableId];
    if (payload == null) {
      throw Exception('Table not found');
    }
    return MenuData.fromJson(payload);
  }

  @override
  Future<OrderReceipt> submitOrder(OrderRequest request) async {
    await Future<void>.delayed(const Duration(milliseconds: 900));
    final orderId = 'ORD-${1000 + _random.nextInt(8999)}';
    _orders[orderId] = _StoredOrder(
      createdAt: DateTime.now(),
      request: request,
    );
    return OrderReceipt(
      orderId: orderId,
      status: OrderStatus.pending,
      estimatedMinutes: 18,
    );
  }

  @override
  Future<OrderStatusSnapshot> fetchOrderStatus(String orderId) async {
    await Future<void>.delayed(const Duration(milliseconds: 300));
    final order = _orders[orderId];
    if (order == null) {
      return OrderStatusSnapshot(
        orderId: orderId,
        status: OrderStatus.served,
        estimatedMinutes: 0,
      );
    }

    final elapsed = DateTime.now().difference(order.createdAt);
    final status = elapsed.inSeconds < 4
        ? OrderStatus.pending
        : elapsed.inSeconds < 8
        ? OrderStatus.confirmed
        : elapsed.inSeconds < 12
        ? OrderStatus.preparing
        : elapsed.inSeconds < 16
        ? OrderStatus.ready
        : OrderStatus.served;

    final estimatedMinutes = switch (status) {
      OrderStatus.pending => 18,
      OrderStatus.confirmed => 14,
      OrderStatus.preparing => 9,
      OrderStatus.ready => 2,
      OrderStatus.served => 0,
    };

    return OrderStatusSnapshot(
      orderId: orderId,
      status: status,
      estimatedMinutes: estimatedMinutes,
    );
  }
}

class _StoredOrder {
  const _StoredOrder({required this.createdAt, required this.request});

  final DateTime createdAt;
  final OrderRequest request;
}

Map<String, dynamic> _menuPayload(String tableId, String restaurantName) {
  return <String, dynamic>{
    'restaurant': <String, dynamic>{
      'id': 'R001',
      'name': restaurantName,
      'table_id': tableId,
    },
    'categories': <Map<String, dynamic>>[
      <String, dynamic>{'id': 1, 'name': 'Appetizers', 'sort_order': 1},
      <String, dynamic>{'id': 2, 'name': 'Main Course', 'sort_order': 2},
      <String, dynamic>{'id': 3, 'name': 'Drinks', 'sort_order': 3},
    ],
    'items': <Map<String, dynamic>>[
      <String, dynamic>{
        'id': 1,
        'name': 'Edamame',
        'description': 'Steamed soybeans with sea salt',
        'price': 5.99,
        'category_id': 1,
        'image_url': null,
        'customization_groups': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 1,
            'name': 'Seasoning',
            'required': false,
            'max_selections': 2,
            'options': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 1,
                'name': 'Sea Salt',
                'price_modifier': 0,
              },
              <String, dynamic>{
                'id': 2,
                'name': 'Truffle Salt',
                'price_modifier': 1.5,
              },
              <String, dynamic>{
                'id': 3,
                'name': 'Chili Flakes',
                'price_modifier': 0.5,
              },
            ],
          },
        ],
      },
      <String, dynamic>{
        'id': 2,
        'name': 'Salmon Sashimi',
        'description': 'Fresh Norwegian salmon, 8 pieces',
        'price': 16.99,
        'category_id': 2,
        'image_url': null,
        'customization_groups': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 2,
            'name': 'Size',
            'required': true,
            'max_selections': 1,
            'options': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 4,
                'name': 'Regular (8pc)',
                'price_modifier': 0,
              },
              <String, dynamic>{
                'id': 5,
                'name': 'Large (12pc)',
                'price_modifier': 8.0,
              },
            ],
          },
        ],
      },
      <String, dynamic>{
        'id': 3,
        'name': 'Green Tea',
        'description': 'Hot Japanese green tea',
        'price': 3.5,
        'category_id': 3,
        'image_url': null,
        'customization_groups': <Map<String, dynamic>>[],
      },
      <String, dynamic>{
        'id': 4,
        'name': 'Chicken Ramen',
        'description': 'Rich chicken broth with chashu, egg, and noodles',
        'price': 14.99,
        'category_id': 2,
        'image_url': null,
        'customization_groups': <Map<String, dynamic>>[
          <String, dynamic>{
            'id': 3,
            'name': 'Spice Level',
            'required': true,
            'max_selections': 1,
            'options': <Map<String, dynamic>>[
              <String, dynamic>{'id': 6, 'name': 'Mild', 'price_modifier': 0},
              <String, dynamic>{'id': 7, 'name': 'Medium', 'price_modifier': 0},
              <String, dynamic>{'id': 8, 'name': 'Spicy', 'price_modifier': 0},
              <String, dynamic>{
                'id': 9,
                'name': 'Extra Spicy',
                'price_modifier': 1.0,
              },
            ],
          },
          <String, dynamic>{
            'id': 4,
            'name': 'Add-ons',
            'required': false,
            'max_selections': 3,
            'options': <Map<String, dynamic>>[
              <String, dynamic>{
                'id': 10,
                'name': 'Extra Egg',
                'price_modifier': 2.0,
              },
              <String, dynamic>{
                'id': 11,
                'name': 'Extra Chashu',
                'price_modifier': 4.0,
              },
              <String, dynamic>{
                'id': 12,
                'name': 'Corn',
                'price_modifier': 1.0,
              },
            ],
          },
        ],
      },
    ],
  };
}