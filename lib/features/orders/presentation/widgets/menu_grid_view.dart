import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:mini_order_management_app/features/orders/presentation/providers/current_order_notifier.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/dynamic_height_grid_view.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/order_card.dart';

class MenuGridView extends ConsumerWidget {
  final List<Map<String, dynamic>> menuItems;
  final ScrollController scrollController;
  final TextEditingController searchController;
  final bool hasMoreItems;

  const MenuGridView({
    super.key,
    required this.menuItems,
    required this.scrollController,
    required this.searchController,
    required this.hasMoreItems,
  });

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return LayoutBuilder(
      builder: (context, constraints) {
        int crossAxisCount = 2;
        if (constraints.maxWidth > 1200) {
          crossAxisCount = 6;
        } else if (constraints.maxWidth > 900) {
          crossAxisCount = 5;
        } else if (constraints.maxWidth > 600) {
          crossAxisCount = 4;
        } else if (constraints.maxWidth > 400) {
          crossAxisCount = 3;
        }

        return Center(
          child: Container(
            constraints: const BoxConstraints(maxWidth: 1800),
            padding: const EdgeInsets.all(16.0),
            margin: const EdgeInsets.all(10),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16.0),
            ),
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.only(bottom: 8.0),
                  child: Wrap(
                    crossAxisAlignment: WrapCrossAlignment.center,
                    spacing: 8.0,
                    runSpacing: 8.0,
                    children: [
                      SizedBox(
                        width: constraints.maxWidth < 400
                            ? double.infinity
                            : 600,
                        child: TextField(
                          controller: searchController,
                          decoration: InputDecoration(
                            hintText: 'Search',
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
                      Icon(
                        Icons.category,
                        size: constraints.maxWidth > 600 ? 40 : 30,
                      ),
                      Icon(
                        Icons.filter_list,
                        size: constraints.maxWidth > 600 ? 40 : 30,
                      ),
                      Icon(
                        Icons.favorite,
                        size: constraints.maxWidth > 600 ? 40 : 30,
                      ),
                      Icon(
                        Icons.star,
                        size: constraints.maxWidth > 600 ? 40 : 30,
                      ),
                    ],
                  ),
                ),
                Expanded(
                  child: DynamicHeightGridView(
                    controller: scrollController,
                    crossAxisCount: crossAxisCount,
                    itemCount: menuItems.length + (hasMoreItems ? 1 : 0),
                    crossAxisSpacing: 8.0,
                    mainAxisSpacing: 8.0,
                    builder: (context, index) {
                      if (index == menuItems.length) {
                        return const Center(
                          child: CircularProgressIndicator(),
                        ); // Loading indicator
                      }
                      return OrderCard(
                        name: menuItems[index]['name'],
                        price: menuItems[index]['price'],
                        isOutOfStock: index % 5 == 0,
                        onTap: () =>
                            ref.read(currentOrderProvider.notifier).addItem({
                              'name': menuItems[index]['name'],
                              'price': menuItems[index]['price'],
                            }),
                        imagePath: menuItems[index]['image'],
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
