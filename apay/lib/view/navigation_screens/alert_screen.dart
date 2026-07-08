
// ========== ALERTS SCREEN ==========
import 'package:apay/utils/my_color.dart';
import 'package:flutter/material.dart';

class AlertsScreen extends StatelessWidget {
  const AlertsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: Scaffold(
        backgroundColor: MyColor.bg,
        body: Column(
          children: [
            _buildAppBar("Alerts"),
            const SizedBox(height: 16),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                children: [
                  _buildAlertCard(context,
                    icon: Icons.payment,
                    title: "Payment Received",
                    subtitle: "You received \$50.00 from John Doe",
                    time: "2 minutes ago",
                    isRead: false,
                  ),
                  _buildAlertCard(context,
                    icon: Icons.send,
                    title: "Transfer Complete",
                    subtitle: "Your transfer of \$120.00 is complete",
                    time: "1 hour ago",
                    isRead: false,
                  ),
                  _buildAlertCard(context,
                    icon: Icons.security,
                    title: "Security Alert",
                    subtitle: "New login detected from Chrome browser",
                    time: "3 hours ago",
                    isRead: true,
                  ),
                  _buildAlertCard(context,
                    icon: Icons.card_giftcard,
                    title: "Promotion",
                    subtitle: "Get 10% cashback on your next transaction",
                    time: "1 day ago",
                    isRead: true,
                  ),
                  _buildAlertCard(context,
                    icon: Icons.warning,
                    title: "Payment Reminder",
                    subtitle: "Your bill payment is due in 3 days",
                    time: "2 days ago",
                    isRead: true,
                  ),
                ],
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
            icon: const Icon(Icons.mark_chat_read_outlined),
            onPressed: () {},
            color: Colors.grey,
          ),
        ],
      ),
    );
  }

  Widget _buildAlertCard(
    BuildContext context, {
    required IconData icon,
    required String title,
    required String subtitle,
    required String time,
    required bool isRead,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 4,
 offset: Offset(0, 2),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            padding: const EdgeInsets.all(10),
            decoration: BoxDecoration(
 color: isRead ? Theme.of(context).colorScheme.surfaceVariant : Theme.of(context).colorScheme.primary.withOpacity(0.1),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(
              icon,
 color: isRead ? Colors.grey : Theme.of(context).colorScheme.primary,
              size: 24,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontWeight: isRead ? FontWeight.w500 : FontWeight.bold,
                    fontSize: 14,
                    color: MyColor.darkText,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(
                    fontSize: 12,
                    color: Colors.grey.shade600,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  time,
                  style: TextStyle(
                    fontSize: 10,
                    color: Colors.grey.shade400,
                  ),
                ),
              ],
            ),
          ),
          if (!isRead)
            Container(
              width: 8,
              height: 8,
 decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.primary,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}


