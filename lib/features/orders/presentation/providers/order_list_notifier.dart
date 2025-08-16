import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_order_management_app/features/orders/data/models/order.dart';
import 'package:mini_order_management_app/features/orders/data/services/order_service.dart';

class OrderListNotifier extends StateNotifier<List<Order>> {
  OrderListNotifier(this._orderService) : super([]);

  final OrderService _orderService;
  String _searchQuery = '';
  String? _filterStatus;

  Future<void> loadOrders() async {
    final allOrders = await _orderService.getOrders();
    _applyFilters(allOrders);
  }

  void setSearchQuery(String query) {
    _searchQuery = query;
    _applyFilters(state); // Reapply filters to current state
  }

  void setFilterStatus(String? status) {
    _filterStatus = status;
    _applyFilters(state); // Reapply filters to current state
  }

  void _applyFilters(List<Order> orders) {
    List<Order> filteredOrders = orders;

    if (_searchQuery.isNotEmpty) {
      filteredOrders = filteredOrders.where((order) {
        return order.customerName.toLowerCase().contains(
              _searchQuery.toLowerCase(),
            ) ||
            order.orderId.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            order.items.any(
              (item) =>
                  item.name.toLowerCase().contains(_searchQuery.toLowerCase()),
            );
      }).toList();
    }

    if (_filterStatus != null && _filterStatus != 'All') {
      filteredOrders = filteredOrders
          .where((order) => order.orderStatus == _filterStatus)
          .toList();
    }

    state = filteredOrders;
  }

  Future<void> addOrder(Order order) async {
    await _orderService.addOrder(order);
    await loadOrders(); // Refresh the list with filters applied
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    await _orderService.updateOrderStatus(orderId, newStatus);
    await loadOrders(); // Refresh the list with filters applied
  }

  Future<void> deleteOrder(String orderId) async {
    await _orderService.deleteOrder(orderId);
    await loadOrders(); // Refresh the list with filters applied
  }
}

final orderListProvider = StateNotifierProvider<OrderListNotifier, List<Order>>(
  (ref) {
    final orderService = ref.watch(orderServiceProvider);
    return OrderListNotifier(orderService);
  },
);
