import 'package:flutter/material.dart';
import 'package:mini_order_management_app/features/orders/presentation/widgets/bottom_nav_button.dart';

class BottomNavBar extends StatelessWidget {
  final int runningOrdersCount;
  final VoidCallback onToggleOrderSummary;
  final VoidCallback onShowOrderPopup;

  const BottomNavBar({
    super.key,
    required this.runningOrdersCount,
    required this.onToggleOrderSummary,
    required this.onShowOrderPopup,
  });

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      top: false,
      child: Container(
        color: Colors.grey[200],
        padding: const EdgeInsets.symmetric(vertical: 8.0, horizontal: 16.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
            Expanded(
              child: BottomNavButton(
                text: 'Running Orders',
                icon: Icons.shopping_cart,
                isHighlighted: true,
                notificationCount: runningOrdersCount,
                onPressed: onShowOrderPopup,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: BottomNavButton(
                text: 'Start Order',
                icon: Icons.handshake_outlined,
                onPressed: onToggleOrderSummary,
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: BottomNavButton(
                text: 'Reprint',
                icon: Icons.print,
                onPressed: () {},
              ),
            ),
            const SizedBox(width: 5),
            Expanded(
              child: BottomNavButton(
                text: 'Print KOT',
                icon: Icons.print,
                onPressed: () {},
              ),
            ),
          ],
        ),
      ),
    );
  }
}
