import 'package:flutter_test/flutter_test.dart';
import 'package:ipot_pos/features/customer_ordering/data/repositories/mock_customer_ordering_repository.dart';
import 'package:ipot_pos/features/customer_ordering/domain/entities/order_entities.dart';

void main() {
  test('mock repository serves menu data', () async {
    final repository = MockCustomerOrderingRepository();
    final menu = await repository.fetchMenu('T001');

    expect(menu.restaurant.tableId, 'T001');
    expect(menu.items, isNotEmpty);
  });

  test('mock repository progresses order status', () async {
    final repository = MockCustomerOrderingRepository();
    const request = OrderRequest(
      tableId: 'T001',
      items: <OrderItemRequest>[],
      customerNote: null,
    );
    final receipt = await repository.submitOrder(request);

    final status = await repository.fetchOrderStatus(receipt.orderId);
    expect(status.orderId, receipt.orderId);
    expect(
      status.status.index,
      inInclusiveRange(0, OrderStatus.values.length - 1),
    );
  });
}