import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_order_management_app/features/orders/data/models/order.dart';
import 'package:mini_order_management_app/features/orders/data/models/order_item.dart';
import 'package:mini_order_management_app/features/orders/presentation/providers/current_order_notifier.dart';
import 'package:mini_order_management_app/features/orders/presentation/providers/order_list_notifier.dart';

class OrderSummaryPanel extends ConsumerStatefulWidget {
  final Function() showAddCustomerDialog;
  final Function() showPaymentPopup;

  const OrderSummaryPanel({
    super.key,
    required this.showAddCustomerDialog,
    required this.showPaymentPopup,
  });

  @override
  ConsumerState<OrderSummaryPanel> createState() => _OrderSummaryPanelState();
}

class _OrderSummaryPanelState extends ConsumerState<OrderSummaryPanel> {
  final GlobalKey<AnimatedListState> _animatedListKey =
      GlobalKey<AnimatedListState>();
  List<Map<String, dynamic>> _animatedListItems =
      []; // Data source for AnimatedList

  @override
  void initState() {
    super.initState();
    _animatedListItems = List.from(
      ref.read(currentOrderProvider)['selectedItems'],
    );
  }

  Widget _buildRemovedItemWidget(
    Map<String, dynamic> item,
    Animation<double> animation,
  ) {
    final rate = int.parse(item['price'].replaceAll('₹', ''));
    final qty = item['qty'];
    final total = rate * qty;
    return SizeTransition(
      sizeFactor: animation,
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 8.0),
        decoration: BoxDecoration(
          border: Border(bottom: BorderSide(color: Colors.grey[300]!)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Image.asset('assets/images/mango.png', width: 30, height: 30),
                const SizedBox(width: 10),
                SizedBox(
                  width: 90,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        item['name'],
                        style: const TextStyle(fontSize: 16),
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        item['price'],
                        style: const TextStyle(
                          fontSize: 12,
                          color: Colors.grey,
                        ),
                      ),
                      const Text(
                        'Refundable',
                        style: TextStyle(fontSize: 10, color: Colors.blue),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.remove, size: 20),
                  onPressed: () =>
                      ref.read(currentOrderProvider.notifier).removeItem(item),
                  color: const Color(0xFF333333),
                ),
                Text('$qty', style: const TextStyle(fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.add, size: 20),
                  onPressed: () =>
                      ref.read(currentOrderProvider.notifier).addItem(item),
                  color: const Color(0xFF333333),
                ),
              ],
            ),
            Row(
              children: [
                Text('₹${total}.00', style: const TextStyle(fontSize: 16)),
                IconButton(
                  icon: const Icon(Icons.close, size: 20),
                  onPressed: () =>
                      ref.read(currentOrderProvider.notifier).removeItem(item),
                  color: const Color(0xFF333333),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  void _syncAnimatedListState(List<Map<String, dynamic>> newItems) {
    final List<Map<String, dynamic>> oldItems = List.from(_animatedListItems);

    for (int i = oldItems.length - 1; i >= 0; i--) {
      final item = oldItems[i];
      if (!newItems.any((nItem) => nItem['name'] == item['name'])) {
        _animatedListKey.currentState?.removeItem(
          i,
          (context, animation) => _buildRemovedItemWidget(item, animation),
          duration: const Duration(milliseconds: 300),
        );
        _animatedListItems.removeAt(i);
      }
    }

    for (int i = 0; i < newItems.length; i++) {
      final newItem = newItems[i];
      final existingIndexInDisplay = _animatedListItems.indexWhere(
        (displayItem) => displayItem['name'] == newItem['name'],
      );

      if (existingIndexInDisplay == -1) {
        _animatedListKey.currentState?.insertItem(
          i,
          duration: const Duration(milliseconds: 300),
        );
        _animatedListItems.insert(i, newItem);
      } else {
        if (_animatedListItems[existingIndexInDisplay]['qty'] !=
            newItem['qty']) {
          _animatedListItems[existingIndexInDisplay]['qty'] = newItem['qty'];
        }
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final currentOrderSelectedItems =
        ref.watch(currentOrderProvider)['selectedItems']
            as List<Map<String, dynamic>>;

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _syncAnimatedListState(currentOrderSelectedItems);
    });

    double baseAmount = currentOrderSelectedItems.fold(
      0.0,
      (sum, item) =>
          sum + (int.parse(item['price'].replaceAll('₹', '')) * item['qty']),
    );

    return Container(
      color: Colors.white,
      padding: const EdgeInsets.all(16.0),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                children: [
                  ElevatedButton(
                    onPressed: () => widget.showPaymentPopup(),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: const Color(0xFFF5A623),
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: const Text(
                      'Dine In',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: const Color(0xFF333333),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: const Text(
                      'Take Away',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                  const SizedBox(width: 8),
                  ElevatedButton(
                    onPressed: () {},
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.grey[300],
                      foregroundColor: const Color(0xFF333333),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(8.0),
                      ),
                    ),
                    child: const Text(
                      'Delivery',
                      style: TextStyle(fontSize: 14),
                    ),
                  ),
                ],
              ),
              DropdownButton<String>(
                value: ref.watch(currentOrderProvider)['selectedTable'],
                items: <String>['T1 (Table)', 'T2 (Table)', 'T3 (Table)'].map((
                  String value,
                ) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                }).toList(),
                onChanged: (String? newValue) {
                  ref
                      .read(currentOrderProvider.notifier)
                      .setSelectedTable(newValue!);
                },
                style: const TextStyle(color: Color(0xFF333333), fontSize: 14),
                dropdownColor: Colors.white,
                underline: Container(height: 2, color: Colors.grey[300]),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Container(
            height: 40,
            decoration: BoxDecoration(
              color: Colors.amber,
              border: Border.all(color: Colors.grey[300]!),
              borderRadius: BorderRadius.circular(8.0),
            ),
            child: Row(
              children: [
                IconButton(
                  icon: const Icon(Icons.add, color: Colors.white),
                  onPressed: widget.showAddCustomerDialog,
                ),
                Expanded(
                  child: GestureDetector(
                    onTap: widget.showAddCustomerDialog,
                    child: const Text(
                      'Customer',
                      style: TextStyle(color: Colors.white),
                    ),
                  ),
                ),
                const Spacer(),
                const Padding(
                  padding: EdgeInsets.symmetric(horizontal: 8.0),
                  child: Text(
                    'Captain',
                    style: TextStyle(color: Colors.white, fontSize: 16),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          Container(
            padding: const EdgeInsets.symmetric(vertical: 8.0),
            color: const Color(0xFFE0E0E0),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  'Item Name',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
                Text('Qty', style: TextStyle(fontWeight: FontWeight.bold)),
                Text('Total', style: TextStyle(fontWeight: FontWeight.bold)),
              ],
            ),
          ),
          Expanded(
            child: AnimatedList(
              key: _animatedListKey,
              initialItemCount: _animatedListItems.length,
              itemBuilder: (context, index, animation) {
                final item = _animatedListItems[index];
                final rate = int.parse(item['price'].replaceAll('₹', ''));
                final qty = item['qty'];
                final total = rate * qty;
                return SizeTransition(
                  sizeFactor: animation,
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 8.0),
                    decoration: BoxDecoration(
                      border: Border(
                        bottom: BorderSide(color: Colors.grey[300]!),
                      ),
                    ),
                    child: Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Row(
                          children: [
                            Image.asset(
                              'assets/images/mango.png',
                              width: 30,
                              height: 30,
                            ),
                            const SizedBox(width: 10),
                            SizedBox(
                              width: 90,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    item['name'],
                                    style: const TextStyle(fontSize: 16),
                                    overflow: TextOverflow.ellipsis,
                                  ),
                                  Text(
                                    item['price'],
                                    style: const TextStyle(
                                      fontSize: 12,
                                      color: Colors.grey,
                                    ),
                                  ),
                                  const Text(
                                    'Refundable',
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: Colors.blue,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            IconButton(
                              icon: const Icon(Icons.remove, size: 20),
                              onPressed: () => ref
                                  .read(currentOrderProvider.notifier)
                                  .removeItem(item),
                              color: const Color(0xFF333333),
                            ),
                            Text('$qty', style: const TextStyle(fontSize: 16)),
                            IconButton(
                              icon: const Icon(Icons.add, size: 20),
                              onPressed: () => ref
                                  .read(currentOrderProvider.notifier)
                                  .addItem(item),
                              color: const Color(0xFF333333),
                            ),
                          ],
                        ),
                        Row(
                          children: [
                            Text(
                              '₹${total}.00',
                              style: const TextStyle(fontSize: 16),
                            ),
                            IconButton(
                              icon: const Icon(Icons.close, size: 20),
                              onPressed: () => ref
                                  .read(currentOrderProvider.notifier)
                                  .removeItem(item),
                              color: const Color(0xFF333333),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Add cooking instructions note (optional)",
            style: TextStyle(decoration: TextDecoration.underline),
          ),
          const Divider(color: Color(0xFFCCCCCC), thickness: 1),
          const SizedBox(height: 10),
          Container(
            decoration: BoxDecoration(
              color: const Color.fromARGB(90, 244, 67, 54),
              borderRadius: BorderRadius.circular(10),
            ),
            padding: const EdgeInsets.all(16),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Text(
                  'Base Amount Payable',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
                Text(
                  '₹${baseAmount.toStringAsFixed(2)}',
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Colors.red,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 10),
          const Text(
            "Select Payment",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceEvenly,
            children: [
              GestureDetector(
                onTap: () {
                  // Cash payment logic
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.money, size: 20, color: Colors.white),
                      SizedBox(height: 5),
                      Text(
                        'Cash',
                        style: TextStyle(fontSize: 16, color: Colors.white),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Card payment logic
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.credit_card,
                        size: 20,
                        color: Color(0xFF333333),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Card',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  // UPI payment logic
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.phone_android,
                        size: 20,
                        color: Color(0xFF333333),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'UPI',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Credit card payment logic
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.credit_card_outlined,
                        size: 20,
                        color: Color(0xFF333333),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Credit',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              GestureDetector(
                onTap: () {
                  // Pay payment logic
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE0E0E0),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  child: const Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_balance,
                        size: 20,
                        color: Color(0xFF333333),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Paytm',
                        style: TextStyle(
                          fontSize: 16,
                          color: Color(0xFF333333),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 20),
          Center(
            child: ElevatedButton(
              onPressed: () {
                final newOrder = Order(
                  customerName: 'Test Customer',
                  orderId: DateTime.now().millisecondsSinceEpoch.toString(),
                  orderStatus: 'Pending',
                  total: baseAmount * 1.05,
                  dateTime: DateTime.now(),
                  items:
                      (ref.watch(currentOrderProvider)['selectedItems']
                              as List<Map<String, dynamic>>)
                          .map(
                            (item) => OrderItem(
                              name: item['name'],
                              quantity: item['qty'],
                              price: double.parse(
                                item['price'].replaceAll('₹', ''),
                              ),
                            ),
                          )
                          .toList(),
                );
                ref.read(orderListProvider.notifier).addOrder(newOrder);
                // Navigator.of(context).pop();
                ref
                    .read(currentOrderProvider.notifier)
                    .clearSelectedItems(); // Clear selected items after checkout
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: const Color(0xFFF5A623),
                foregroundColor: Colors.white,
                padding: const EdgeInsets.symmetric(
                  horizontal: 40,
                  vertical: 12,
                ),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8.0),
                ),
              ),
              child: const Text('Checkout', style: TextStyle(fontSize: 16)),
            ),
          ),
        ],
      ),
    );
  }
}
