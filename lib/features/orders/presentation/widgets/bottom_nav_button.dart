import 'package:flutter/material.dart';

class BottomNavButton extends StatelessWidget {
  final String text;
  final IconData icon;
  final bool isHighlighted;
  final int? notificationCount;
  final VoidCallback onPressed;

  const BottomNavButton({
    super.key,
    required this.text,
    required this.icon,
    this.isHighlighted = false,
    this.notificationCount,
    required this.onPressed,
  });

  @override
  Widget build(BuildContext context) {
    return OutlinedButton.icon(
      style: OutlinedButton.styleFrom(
        side: BorderSide(
          color: isHighlighted ? const Color(0xFFF5A623) : Colors.grey,
        ),
        backgroundColor: isHighlighted ? const Color(0xFFF5A623) : Colors.white,
        foregroundColor: isHighlighted ? Colors.white : Colors.grey[700],
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.0)),
        padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
      ),
      onPressed: onPressed,
      icon: Icon(icon, size: 20),
      label: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(text),
          if (notificationCount != null && notificationCount! > 0)
            Padding(
              padding: const EdgeInsets.only(left: 4.0),
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.red,
                  borderRadius: BorderRadius.circular(10),
                ),
                child: Text(
                  '$notificationCount',
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 10,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ),
        ],
      ),
    );
  }
}
