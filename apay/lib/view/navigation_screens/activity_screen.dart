

// ========== ACTIVITY SCREEN ==========
import 'package:apay/controller/payment.dart';
import 'package:apay/utils/my_color.dart';
import 'package:apay/widgets/payment/activity_tile.dart';
import 'package:flutter/material.dart';

class ActivityScreen extends StatelessWidget {
  const ActivityScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final HomeController controller = HomeController();
    
    return SafeArea(
      child: Scaffold(
        backgroundColor: MyColor.bg,
        body: Column(
          children: [
            _buildAppBar("Activity"),
            const SizedBox(height: 16),
            Expanded(
              child: ListView.builder(
                itemCount: controller.activities.length,
                padding: const EdgeInsets.symmetric(horizontal: 16),
                itemBuilder: (context, index) {
                  return ActivityTile(model: controller.activities[index]);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildAppBar(String title) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 16, 16, 8),
      child: Row(
        children: [
          const SizedBox(width: 10),
          Image.asset(
            'assets/images/logo.png',
            height: 32,
            fit: BoxFit.contain,
            errorBuilder: (context, error, stackTrace) => const Text(
              "äPay",
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ),
          const Spacer(),
          Text(
            title,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: MyColor.darkText,
            ),
          ),
          const Spacer(),
          IconButton(
            icon: const Icon(Icons.filter_list),
            onPressed: () {},
            color: Colors.grey,
          ),
        ],
      ),
    );
  }
}



