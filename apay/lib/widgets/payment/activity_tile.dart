import 'package:apay/model/payment.dart';
import 'package:apay/utils/my_color.dart';
import 'package:flutter/material.dart';

class ActivityTile extends StatelessWidget {
  final ActivityModel model;

  const ActivityTile({super.key, required this.model});

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 12,
      ), // Tighter padding
      decoration: BoxDecoration(
        color: MyColor.white,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22, // Reduced from 28
            backgroundColor: Colors.grey.shade100,
            child: Text(
              model.icon,
              style: const TextStyle(
                fontSize: 20, // Reduced from 26
                fontWeight: FontWeight.bold,
                color: MyColor.darkText,
              ),
            ),
          ),

          const SizedBox(width: 14), // Reduced from 18

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  model.name,
                  style: const TextStyle(
                    fontSize: 16, // Reduced from 22
                    fontWeight: FontWeight.w600,
                    color: MyColor.darkText,
                  ),
                ),
                const SizedBox(height: 3), // Reduced from 5
                Text(
                  model.time,
                  style: const TextStyle(
                    color: MyColor.lightText,
                    fontSize: 13, // Reduced from 17
                  ),
                ),
              ],
            ),
          ),

          Text(
            model.amount,
            style: TextStyle(
              color: model.isIncome ? MyColor.green : MyColor.red,
              fontSize: 16, // Reduced from 22
              fontWeight: FontWeight.w700,
            ),
          ),
        ],
      ),
    );
  }
}
