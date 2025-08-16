import 'package:hive/hive.dart';

part 'order_item.g.dart';

@HiveType(typeId: 1)
class OrderItem extends HiveObject {
  @HiveField(0)
  final String name;
  @HiveField(1)
  final int quantity;
  @HiveField(2)
  final double price;

  OrderItem({required this.name, required this.quantity, required this.price});
}
