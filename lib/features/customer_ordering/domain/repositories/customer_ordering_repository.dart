import '../entities/menu_entities.dart';
import '../entities/order_entities.dart';

abstract class CustomerOrderingRepository {
  Future<MenuData> fetchMenu(String tableId);
  Future<OrderReceipt> submitOrder(OrderRequest request);
  Future<OrderStatusSnapshot> fetchOrderStatus(String orderId);
}