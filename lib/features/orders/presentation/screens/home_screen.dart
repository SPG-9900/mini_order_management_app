import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_order_management_app/features/orders/presentation/providers/order_list_notifier.dart';
import 'dart:convert';
import 'package:mini_order_management_app/features/orders/presentation/providers/current_order_notifier.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/add_customer_dialog.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/payment_details_dialog.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/order_popup_dialog.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/menu_grid_view.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/order_summary_panel.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/bottom_nav_bar.dart';

class HomeScreen extends ConsumerStatefulWidget {
  const HomeScreen({super.key});

  @override
  ConsumerState<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends ConsumerState<HomeScreen> {
  List<Map<String, dynamic>> _menuItems = [];
  bool _showOrderSummary = false;
  final TextEditingController _searchController = TextEditingController();
  List<Map<String, dynamic>> _filteredMenuItems = [];
  final ScrollController _scrollController = ScrollController();
  int _currentPage = 0;
  final int _itemsPerPage = 20; // Adjust as needed
  bool _isLoadingMore = false;
  bool _hasMoreItems = true;

  @override
  void initState() {
    super.initState();
    _loadMenuItems();
    _searchController.addListener(_filterMenuItems);
    _scrollController.addListener(_onScroll);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      ref.read(orderListProvider.notifier).loadOrders();
    });
  }

  @override
  void dispose() {
    _searchController.removeListener(_filterMenuItems);
    _searchController.dispose();
    _scrollController.removeListener(_onScroll);
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _loadMenuItems() async {
    final String response = await rootBundle.loadString(
      'assets/data/mock_menu_data.json',
    );
    final data = await json.decode(response);
    setState(() {
      _menuItems = List<Map<String, dynamic>>.from(data);
      _filteredMenuItems = _menuItems.take(_itemsPerPage).toList();
      _hasMoreItems = _menuItems.length > _itemsPerPage;
      _currentPage = 0;
    });
  }

  void _filterMenuItems() {
    final query = _searchController.text.toLowerCase();
    setState(() {
      _filteredMenuItems = _menuItems.where((item) {
        return item['name'].toLowerCase().contains(query);
      }).toList();
      _hasMoreItems = false; // Disable lazy loading when search is active
    });
  }

  void _onScroll() {
    if (_scrollController.position.pixels ==
            _scrollController.position.maxScrollExtent &&
        !_isLoadingMore &&
        _hasMoreItems) {
      _loadMoreMenuItems();
    }
  }

  Future<void> _loadMoreMenuItems() async {
    if (_isLoadingMore || !_hasMoreItems) return;

    setState(() {
      _isLoadingMore = true;
    });

    await Future.delayed(
      const Duration(milliseconds: 500),
    ); // Simulate network delay

    final int startIndex = (_currentPage + 1) * _itemsPerPage;
    final int endIndex = startIndex + _itemsPerPage;

    final List<Map<String, dynamic>> newItems = _menuItems.sublist(
      startIndex.clamp(0, _menuItems.length),
      endIndex.clamp(0, _menuItems.length),
    );

    setState(() {
      _filteredMenuItems.addAll(newItems);
      _currentPage++;
      _isLoadingMore = false;
      _hasMoreItems = _filteredMenuItems.length < _menuItems.length;
    });
  }

  void _toggleOrderSummary() {
    setState(() {
      _showOrderSummary = !_showOrderSummary;
    });
  }

  void _showAddCustomerDialog() {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return const AddCustomerDialog();
      },
    );
  }

  void _showOrderPopup() {
    final selectedItems = ref.read(currentOrderProvider)['selectedItems'];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return OrderPopupDialog(selectedItems: selectedItems);
      },
    );
  }

  void _showPaymentPopup() {
    final selectedItems = ref.read(currentOrderProvider)['selectedItems'];
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return PaymentDetailsDialog(selectedItems: selectedItems);
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final orders = ref.watch(orderListProvider);

    final runningOrdersCount =
        orders.length; // Placeholder for actual running orders count

    return SafeArea(
      child: DefaultTabController(
        length: _menuItems.map((e) => e['category']).toSet().length + 1,
        child: Scaffold(
          backgroundColor: const Color.fromARGB(179, 230, 227, 227),
          appBar: AppBar(
            centerTitle: false,
            backgroundColor: const Color(0xFFF5A623),
            leading: const Icon(Icons.menu, color: Colors.white),
            title: const Text(
              'Billing / New Order',
              style: TextStyle(color: Colors.white),
            ),
            actions: [
              TextButton.icon(
                onPressed: () {
                  ref.read(orderListProvider.notifier).loadOrders();
                },
                icon: const Icon(Icons.refresh, color: Colors.white),
                label: const Text(
                  'Refresh',
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          ),
          body: _showOrderSummary
              ? Row(
                  children: [
                    Expanded(
                      flex: 2,
                      child: Column(
                        children: [
                          Container(
                            color: Colors.white,
                            child: TabBar(
                              isScrollable: true,
                              indicatorColor: Colors.black,
                              labelColor: Colors.black,
                              unselectedLabelColor: Colors.black54,
                              onTap: (index) {
                                setState(() {});
                              },
                              tabs: [
                                'All',
                                ..._menuItems.map((e) => e['category']).toSet(),
                              ].map((category) => Tab(text: category)).toList(),
                            ),
                          ),
                          Expanded(
                            child: TabBarView(
                              children:
                                  [
                                        'All',
                                        ..._menuItems
                                            .map((e) => e['category'])
                                            .toSet(),
                                      ]
                                      .map(
                                        (category) => MenuGridView(
                                          menuItems: category == 'All'
                                              ? _filteredMenuItems
                                              : _filteredMenuItems
                                                    .where(
                                                      (item) =>
                                                          item['category'] ==
                                                          category,
                                                    )
                                                    .toList(),
                                          scrollController: _scrollController,
                                          searchController: _searchController,
                                          hasMoreItems: _hasMoreItems,
                                        ),
                                      )
                                      .toList(),
                            ),
                          ),
                        ],
                      ),
                    ),
                    Expanded(
                      flex: 1,
                      child: OrderSummaryPanel(
                        showAddCustomerDialog: _showAddCustomerDialog,
                        showPaymentPopup: _showPaymentPopup,
                      ),
                    ),
                  ],
                )
              : Column(
                  children: [
                    Container(
                      color: Colors.white,
                      child: TabBar(
                        isScrollable: true,
                        indicatorColor: Colors.black,
                        labelColor: Colors.black,
                        unselectedLabelColor: Colors.black54,
                        onTap: (index) {
                          setState(() {});
                        },
                        tabs: [
                          'All',
                          ..._menuItems.map((e) => e['category']).toSet(),
                        ].map((category) => Tab(text: category)).toList(),
                      ),
                    ),
                    Expanded(
                      child: TabBarView(
                        children:
                            [
                                  'All',
                                  ..._menuItems
                                      .map((e) => e['category'])
                                      .toSet(),
                                ]
                                .map(
                                  (category) => MenuGridView(
                                    menuItems: category == 'All'
                                        ? _filteredMenuItems
                                        : _filteredMenuItems
                                              .where(
                                                (item) =>
                                                    item['category'] ==
                                                    category,
                                              )
                                              .toList(),
                                    scrollController: _scrollController,
                                    searchController: _searchController,
                                    hasMoreItems: _hasMoreItems,
                                  ),
                                )
                                .toList(),
                      ),
                    ),
                  ],
                ),
          bottomNavigationBar: BottomNavBar(
            runningOrdersCount: runningOrdersCount,
            onShowOrderPopup: _showOrderPopup,
            onToggleOrderSummary: _toggleOrderSummary,
          ),
        ),
      ),
    );
  }
}
