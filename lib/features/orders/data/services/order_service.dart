import 'package:hive/hive.dart';
import 'package:mini_order_management_app/features/orders/data/models/order.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

class OrderService {
  static const String _orderBoxName = 'orders';
  static const int _maxRetries = 3;
  static const Duration _retryDelay = Duration(seconds: 1);

  Future<Box<Order>> _openBox() async {
    try {
      return await Hive.openBox<Order>(_orderBoxName);
    } catch (e) {
      print('Error opening Hive box: $e');
      rethrow; // Re-throw the exception after logging
    }
  }

  Future<void> addOrder(Order order) async {
    for (int i = 0; i < _maxRetries; i++) {
      try {
        final box = await _openBox();
        await box.add(order);
        return;
      } catch (e) {
        print('Error adding order (attempt ${i + 1}/$_maxRetries): $e');
        if (i < _maxRetries - 1) {
          await Future.delayed(_retryDelay);
        } else {
          rethrow; // Re-throw after last retry attempt
        }
      }
    }
  }

  Future<List<Order>> getOrders() async {
    try {
      final box = await _openBox();
      return box.values.toList();
    } catch (e) {
      print('Error getting orders: $e');
      return []; // Return empty list on error
    }
  }

  Future<void> updateOrderStatus(String orderId, String newStatus) async {
    try {
      final box = await _openBox();
      final orderIndex = box.values.toList().indexWhere(
        (order) => order.orderId == orderId,
      );
      if (orderIndex != -1) {
        final order = box.getAt(orderIndex)!;
        order.orderStatus = newStatus;
        await order.save();
      }
    } catch (e) {
      print('Error updating order status: $e');
      rethrow; // Re-throw the exception after logging
    }
  }

  Future<void> deleteOrder(String orderId) async {
    try {
      final box = await _openBox();
      final orderToDelete = box.values.firstWhere(
        (order) => order.orderId == orderId,
      );
      await orderToDelete.delete();
    } catch (e) {
      print('Error deleting order: $e');
      rethrow; // Re-throw the exception after logging
    }
  }
}

final orderServiceProvider = Provider<OrderService>((ref) => OrderService());
