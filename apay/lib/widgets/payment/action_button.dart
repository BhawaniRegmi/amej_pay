import 'package:apay/utils/my_color.dart';
import 'package:flutter/material.dart';

class ActionButton extends StatelessWidget {
  final IconData icon;
  final String title;

  const ActionButton({super.key, required this.icon, required this.title});

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      height: 78, // 🔒 Fixed height lock
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 8),
        decoration: BoxDecoration(
          color: MyColor.cyan,
          borderRadius: BorderRadius.circular(16),
        ),
        child: Column(
          mainAxisAlignment:
              MainAxisAlignment.center, // Centers icon & text vertically
          children: [
            Icon(icon, color: MyColor.white, size: 22),
            const SizedBox(height: 4),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: MyColor.primaryBlue,
                fontWeight: FontWeight.w600,
                fontSize: 12,
                height: 1.1, // Keeps line spacing snug
              ),
            ),
          ],
        ),
      ),
    );
  }
}
