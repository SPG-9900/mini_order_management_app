import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_order_management_app/features/orders/presentation/providers/order_list_notifier.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/order_details_card.dart';

class OrderListScreen extends ConsumerStatefulWidget {
  const OrderListScreen({super.key});

  @override
  ConsumerState<OrderListScreen> createState() => _OrderListScreenState();
}

class _OrderListScreenState extends ConsumerState<OrderListScreen> {
  final TextEditingController _searchController = TextEditingController();
  String? _selectedStatusFilter;

  @override
  void initState() {
    super.initState();
    _searchController.addListener(() {
      ref
          .read(orderListProvider.notifier)
          .setSearchQuery(_searchController.text);
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(orderListProvider);
    final runningOrders = orders
        .where((order) => order.orderStatus != 'Completed')
        .toList();
    final completedOrders = orders
        .where((order) => order.orderStatus == 'Completed')
        .toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(8.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search orders...',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 8.0),
          child: DropdownButtonFormField<String>(
            value: _selectedStatusFilter,
            hint: const Text('Filter by Status'),
            decoration: InputDecoration(
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8.0),
                borderSide: BorderSide.none,
              ),
              filled: true,
              fillColor: Colors.grey[200],
            ),
            items: <String>['All', 'Pending', 'Preparing', 'Completed']
                .map<DropdownMenuItem<String>>((String value) {
                  return DropdownMenuItem<String>(
                    value: value,
                    child: Text(value),
                  );
                })
                .toList(),
            onChanged: (String? newValue) {
              setState(() {
                _selectedStatusFilter = newValue;
              });
              ref.read(orderListProvider.notifier).setFilterStatus(newValue);
            },
          ),
        ),
        DefaultTabController(
          length: 2,
          child: Column(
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
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: TabBarView(
                  children: [
                    // Content for 'Running' tab
                    runningOrders.isEmpty
                        ? const Center(child: Text('No Running Orders'))
                        : ListView.builder(
                            itemCount: runningOrders.length,
                            itemBuilder: (context, index) {
                              final order = runningOrders[index];
                              return OrderDetailsCard(
                                date: order.dateTime
                                    .toLocal()
                                    .toIso8601String()
                                    .split('T')[0],
                                type: order.orderStatus,
                                orderId: order.orderId,
                                customerId: order.customerName,
                                items: order.items,
                                totalAmount: order.total,
                                tokens: const [
                                  10,
                                ], // Placeholder as tokens are not in Order model
                              );
                            },
                          ),
                    // Content for 'Completed' tab
                    completedOrders.isEmpty
                        ? const Center(child: Text('No Completed Orders'))
                        : ListView.builder(
                            itemCount: completedOrders.length,
                            itemBuilder: (context, index) {
                              final order = completedOrders[index];
                              return OrderDetailsCard(
                                date: order.dateTime
                                    .toLocal()
                                    .toIso8601String()
                                    .split('T')[0],
                                type: order.orderStatus,
                                orderId: order.orderId,
                                customerId: order.customerName,
                                items: order.items,
                                totalAmount: order.total,
                                tokens: const [
                                  10,
                                ], // Placeholder as tokens are not in Order model
                              );
                            },
                          ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
