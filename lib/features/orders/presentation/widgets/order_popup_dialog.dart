import 'package:flutter/material.dart';
import 'package:mini_order_management_app/features/orders/data/models/order_item.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/order_details_card.dart';

class OrderPopupDialog extends StatelessWidget {
  final List<Map<String, dynamic>> selectedItems;

  const OrderPopupDialog({super.key, required this.selectedItems});

  @override
  Widget build(BuildContext context) {
    return DefaultTabController(
      length: 2, // For 'Running' and 'Completed' tabs
      child: AlertDialog(
        insetPadding: const EdgeInsets.all(10),
        contentPadding: const EdgeInsets.all(0),
        backgroundColor: const Color.fromARGB(
          255,
          235,
          234,
          234,
        ), // Set background color to green
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        title: Container(
          padding: const EdgeInsets.all(16.0),
          decoration: const BoxDecoration(
            border: Border(bottom: BorderSide(color: Colors.grey, width: 0.5)),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              const Text(
                'Order',
                style: TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF333333),
                ),
              ),
              IconButton(
                icon: const Icon(Icons.close, color: Color(0xFF333333)),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ],
          ),
        ),
        content: Container(
          width: 600,
          padding: const EdgeInsets.all(16.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                decoration: BoxDecoration(
                  color: const Color(0xFFEEEEEE),
                  borderRadius: BorderRadius.circular(8.0),
                ),
                child: TabBar(
                  indicator: BoxDecoration(
                    color: const Color(0xFFF5A623),
                    borderRadius: BorderRadius.circular(8.0),
                  ),
                  labelColor: Colors.white,
                  unselectedLabelColor: Colors.grey,
                  indicatorSize: TabBarIndicatorSize.tab,
                  tabs: const [
                    Tab(text: 'Running'),
                    Tab(text: 'Completed'),
                  ],
                  onTap: (index) {
                    // Handle tab selection
                  },
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: TabBarView(
                  children: [
                    // Content for 'Running' tab
                    SingleChildScrollView(
                      child: Column(
                        children: [
                          Row(
                            children: [
                              Switch(
                                value: true,
                                onChanged: (value) {},
                                activeColor: const Color(0xFFF5A623),
                              ),
                              const Text('Yesterday'),
                            ],
                          ),
                          const SizedBox(height: 10),
                          OrderDetailsCard(
                            date: 'Yesterday',
                            type: 'Dine In',
                            orderId: '11',
                            customerId: '112024081500015',
                            items: [
                              OrderItem(
                                name: 'Mango Juice',
                                price: 70.00,
                                quantity: 2,
                              ),
                              OrderItem(
                                name: 'Watermelon Juice',
                                price: 70.00,
                                quantity: 2,
                              ),
                              OrderItem(
                                name: 'Juice',
                                price: 70.00,
                                quantity: 2,
                              ),
                            ],
                            totalAmount: 320.00,
                            tokens: const [10, 15, 19, 20],
                          ),
                          OrderDetailsCard(
                            date: 'Yesterday',
                            type: 'Dine In',
                            orderId: '12',
                            customerId: '112024081500015',
                            items: [
                              OrderItem(
                                name: 'Chips',
                                price: 50.00,
                                quantity: 2,
                              ),
                            ],
                            totalAmount: 100.00,
                            tokens: const [10],
                          ),
                          OrderDetailsCard(
                            date: 'Yesterday',
                            type: 'Take Away',
                            orderId: '13',
                            customerId: '',
                            items: [
                              OrderItem(
                                name: 'Chips',
                                price: 50.00,
                                quantity: 2,
                              ),
                            ],
                            totalAmount: 100.00,
                            tokens: const [10, 15],
                          ),
                        ],
                      ),
                    ),
                    // Content for 'Completed' tab
                    const Center(child: Text('Completed Orders Here')),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
