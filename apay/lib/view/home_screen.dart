import 'package:apay/controller/payment.dart';
import 'package:apay/view/navigation_screens/activity_screen.dart';
import 'package:apay/view/navigation_screens/alert_screen.dart';
import 'package:apay/view/navigation_screens/home_content.dart';
import 'package:apay/view/navigation_screens/payment_screen.dart';
import 'package:apay/view/navigation_screens/scan_screen.dart';
import 'package:apay/view/payment/qrScanner.dart';
import 'package:apay/view/payment/send_money.dart';
import 'package:flutter/material.dart';
import '../utils/my_color.dart';

import 'profile_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final HomeController controller = HomeController();
  int currentIndex = 0;

  final List<Widget> _screens = [
    WalletHomeScreen(),
    PaymentMethodsScreen(),
    QRScannerScreen(),
    SendMoneyScreen(),
    ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      body: IndexedStack(
        index: currentIndex,
        children: _screens,
      ),
      bottomNavigationBar: _buildBottomNavigationBar(),
    );
  }

  Widget _buildBottomNavigationBar() {
    return Container(
      decoration: BoxDecoration(
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 6,
 offset: Offset(0, -2),
          ),
        ],
      ),
      child: BottomNavigationBar(
        currentIndex: currentIndex,
        onTap: (value) {
          setState(() => currentIndex = value);
        },
        type: BottomNavigationBarType.fixed,
        selectedItemColor: Theme.of(context).bottomNavigationBarTheme.selectedItemColor,
        unselectedItemColor: Theme.of(context).bottomNavigationBarTheme.unselectedItemColor,
        selectedLabelStyle: const TextStyle(
          fontWeight: FontWeight.w600,
          fontSize: 10,
        ),
        showSelectedLabels: true,
        showUnselectedLabels: false,
        items: [
          const BottomNavigationBarItem(
            icon: Icon(Icons.home_outlined, size: 20),
            activeIcon: Icon(Icons.home, size: 20),
            label: "Home",
          ),
 BottomNavigationBarItem(
            icon: Icon(Icons.note, size: 20),
            activeIcon: Icon(Icons.note, size: 20),
            label: "Card",
          ),
          BottomNavigationBarItem(
            icon: Container(
              margin: const EdgeInsets.only(bottom: 4),
 child: CircleAvatar(
                radius: 18,
                backgroundColor: Theme.of(context).colorScheme.primary,
                child: Icon(
                  Icons.qr_code_scanner,
                  color: Colors.white,
                  size: 20,
                ),
              ),
            ),
            label: "Scan",
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.send, size: 20),
            activeIcon: Icon(Icons.send, size: 20),
            label: "Money",
          ),
          const BottomNavigationBarItem(
            icon: Icon(Icons.person_outline, size: 20),
            activeIcon: Icon(Icons.person, size: 20),
            label: "Profile",
          ),
        ],
      ),
    );
  }
}
