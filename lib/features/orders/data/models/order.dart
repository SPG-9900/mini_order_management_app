import 'package:hive/hive.dart';
import 'package:mini_order_management_app/features/orders/data/models/order_item.dart';

part 'order.g.dart';

@HiveType(typeId: 0)
class Order extends HiveObject {
  @HiveField(0)
  final String customerName;
  @HiveField(1)
  final String orderId;
  @HiveField(2)
  String orderStatus;
  @HiveField(3)
  final double total;
  @HiveField(4)
  final DateTime dateTime;
  @HiveField(5)
  final List<OrderItem> items;

  Order({
    required this.customerName,
    required this.orderId,
    required this.orderStatus,
    required this.total,
    required this.dateTime,
    required this.items,
  });
}
