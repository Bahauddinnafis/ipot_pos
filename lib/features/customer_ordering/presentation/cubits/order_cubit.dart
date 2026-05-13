import 'dart:async';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../domain/entities/cart_entities.dart';
import '../../domain/entities/order_entities.dart';
import '../../domain/repositories/customer_ordering_repository.dart';

class OrderState {
  const OrderState({
    this.isSubmitting = false,
    this.receipt,
    this.statusSnapshot,
    this.errorMessage,
  });

  final bool isSubmitting;
  final OrderReceipt? receipt;
  final OrderStatusSnapshot? statusSnapshot;
  final String? errorMessage;

  OrderState copyWith({
    bool? isSubmitting,
    OrderReceipt? receipt,
    OrderStatusSnapshot? statusSnapshot,
    String? errorMessage,
  }) {
    return OrderState(
      isSubmitting: isSubmitting ?? this.isSubmitting,
      receipt: receipt ?? this.receipt,
      statusSnapshot: statusSnapshot ?? this.statusSnapshot,
      errorMessage: errorMessage,
    );
  }
}

class OrderCubit extends Cubit<OrderState> {
  OrderCubit(this._repository) : super(const OrderState());

  final CustomerOrderingRepository _repository;
  Timer? _pollingTimer;

  Future<OrderReceipt?> submitOrder({
    required String tableId,
    required List<CartLineItem> cartItems,
    required String? customerNote,
  }) async {
    emit(state.copyWith(isSubmitting: true, errorMessage: null));

    try {
      final request = buildOrderRequest(
        tableId: tableId,
        items: cartItems,
        customerNote: customerNote,
      );
      final receipt = await _repository.submitOrder(request);
      emit(state.copyWith(isSubmitting: false, receipt: receipt));
      return receipt;
    } catch (error) {
      emit(
        state.copyWith(
          isSubmitting: false,
          errorMessage: 'Could not submit the order: $error',
        ),
      );
      return null;
    }
  }

  void startPolling(String orderId) {
    _pollingTimer?.cancel();
    _pollingTimer = Timer.periodic(const Duration(seconds: 3), (timer) async {
      final snapshot = await _repository.fetchOrderStatus(orderId);
      emit(state.copyWith(statusSnapshot: snapshot));
      if (snapshot.status == OrderStatus.served) {
        timer.cancel();
      }
    });
  }

  Future<OrderStatusSnapshot> refreshStatus(String orderId) async {
    final snapshot = await _repository.fetchOrderStatus(orderId);
    emit(state.copyWith(statusSnapshot: snapshot));
    return snapshot;
  }

  @override
  Future<void> close() {
    _pollingTimer?.cancel();
    return super.close();
  }
}