
// // lib/view/navigation_screens/wallet_home_screen.dart
// import 'package:apay/model/profile_model.dart';
// import 'package:apay/provider/balance_provider.dart';
// import 'package:apay/service/shared_preference.dart';

// import 'package:apay/view/currency/currency_exchange_dialog.dart';
// import 'package:apay/view/login_screen.dart';
// import 'package:apay/view/payment/load_fund.dart';
// import 'package:apay/view/payment/payment_request.dart';
// import 'package:apay/view/payment/qrScanner.dart';
// import 'package:apay/view/payment/send_money.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'dart:async';

// class WalletHomeScreen extends StatefulWidget {
//  WalletHomeScreen({super.key});

//   @override
//   State<WalletHomeScreen> createState() => _WalletHomeScreenState();
// }

// class _WalletHomeScreenState extends State<WalletHomeScreen>
//     with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
//   @override
//   bool get wantKeepAlive => true;

//   // ============ SERVICES ============
//   final PreferencesService _prefs = PreferencesService();

//   // ============ STATE VARIABLES ============
//   String selectedCurrency = "USD";
//   String selectedCurrencySymbol = "\$";
//   double currentBalance = 0.0;
//   bool isLoading = true;
//   bool isRefreshing = false;
//   String userImage = "";
//   String userName = "";
//   int notificationCount = 0;
//   List<Activity> recentActivities = [];
//   int buyRate = 0;
//   int sellRate = 0;

//   // Display variables for converted balance
//   String _displayCurrency = "USD";
//   String _displayCurrencySymbol = "\$";
//   double _displayBalance = 0.0;

//   ProfileModel? _profileData;

//   // Connectivity
//   final Connectivity _connectivity = Connectivity();
//   late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
//   bool _isConnected = true;

//   // Debounce for refresh
//   Timer? _refreshDebounce;

//   // User tracking
//   String? _currentUserId;
//   String? _lastUserId;

//   // ============ CURRENCY MANAGEMENT ============

//   // Constants for SharedPreferences keys
//   static const String _prefSelectedCurrency = 'selected_currency';
//   static const String _prefSelectedCurrencySymbol = 'selected_currency_symbol';
//   static const String _prefDisplayCurrency = 'display_currency';
//   static const String _prefDisplayCurrencySymbol = 'display_currency_symbol';
//   static const String _prefDisplayBalance = 'display_balance';

//   // Load saved currency preferences
//   Future<void> _loadCurrencyPreferences() async {
//     try {
//       final savedCurrency = await _prefs.getString(_prefSelectedCurrency);
//       final savedSymbol = await _prefs.getString(_prefSelectedCurrencySymbol);
//       final savedDisplayCurrency = await _prefs.getString(_prefDisplayCurrency);
//       final savedDisplaySymbol = await _prefs.getString(
//         _prefDisplayCurrencySymbol,
//       );
//       final savedDisplayBalance = await _prefs.getDouble(_prefDisplayBalance);

//       setState(() {
//         if (savedCurrency != null) {
//           selectedCurrency = savedCurrency;
//         }
//         if (savedSymbol != null) {
//           selectedCurrencySymbol = savedSymbol;
//         }
//         if (savedDisplayCurrency != null) {
//           _displayCurrency = savedDisplayCurrency;
//         }
//         if (savedDisplaySymbol != null) {
//           _displayCurrencySymbol = savedDisplaySymbol;
//         }
//         if (savedDisplayBalance != null) {
//           _displayBalance = savedDisplayBalance;
//         }
//       });

//       print('✅ Loaded currency preferences: $selectedCurrency');
//     } catch (e) {
//       print('❌ Error loading currency preferences: $e');
//     }
//   }

//   // Save currency preferences
//   Future<void> _saveCurrencyPreferences() async {
//     try {
//       await _prefs.setString(_prefSelectedCurrency, selectedCurrency);
//       await _prefs.setString(
//         _prefSelectedCurrencySymbol,
//         selectedCurrencySymbol,
//       );
//       await _prefs.setString(_prefDisplayCurrency, _displayCurrency);
//       await _prefs.setString(
//         _prefDisplayCurrencySymbol,
//         _displayCurrencySymbol,
//       );
//       await _prefs.setDouble(_prefDisplayBalance, _displayBalance);

//       print('✅ Saved currency preferences: $selectedCurrency');
//     } catch (e) {
//       print('❌ Error saving currency preferences: $e');
//     }
//   }

//   // Clear currency preferences (when user logs out)
//   Future<void> _clearCurrencyPreferences() async {
//     try {
//       await _prefs.remove(_prefSelectedCurrency);
//       await _prefs.remove(_prefSelectedCurrencySymbol);
//       await _prefs.remove(_prefDisplayCurrency);
//       await _prefs.remove(_prefDisplayCurrencySymbol);
//       await _prefs.remove(_prefDisplayBalance);

//       // Reset to USD
//       _resetToUSD();

//       print('✅ Cleared currency preferences');
//     } catch (e) {
//       print('❌ Error clearing currency preferences: $e');
//     }
//   }

//   // Reset to USD
//   void _resetToUSD() {
//     setState(() {
//       _displayBalance = currentBalance;
//       _displayCurrency = "USD";
//       _displayCurrencySymbol = "\$";
//       selectedCurrency = "USD";
//       selectedCurrencySymbol = "\$";
//     });
//     _saveCurrencyPreferences();
//     print('🔄 Reset currency to USD');
//   }

//   // Update selected currency
//   void _updateSelectedCurrency(String currencyCode, String symbol) {
//     setState(() {
//       selectedCurrency = currencyCode;
//       selectedCurrencySymbol = symbol;
//     });
//     BalanceProvider().setCurrency(currencyCode, symbol);
//     _saveCurrencyPreferences();
//   }

//   // Update display balance and currency
//   void _updateBalance(double amount, String currency, String symbol) {
//     setState(() {
//       _displayBalance = amount;
//       _displayCurrency = currency;
//       _displayCurrencySymbol = symbol;
//     });
//     BalanceProvider().setBalance(amount);
//     BalanceProvider().setCurrency(currency, symbol);
//     _saveCurrencyPreferences();
//   }

//   // ============ INIT ============

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     print('🏠 WalletHomeScreen - INIT STATE');
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     _initConnectivity();
//     _loadUserData();
//   }

//   @override
//   void dispose() {
//     _refreshDebounce?.cancel();
//     _connectivitySubscription.cancel();
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   // ============ DATA LOADING ============

//   Future<void> _loadUserData() async {
//     try {
//       // Check if user changed
//       await _checkUserChange();

//       setState(() {
//         isLoading = true;
//       });

//       // Load saved currency preferences first
//       await _loadCurrencyPreferences();

//       // Fetch fresh data from API
//       await Future.wait([_fetchUserData(), _fetchTransactions()]);

//       setState(() {
//         isLoading = false;
//       });

//       print('✅ All data loaded successfully');
//     } catch (e) {
//       print('❌ Error loading user data: $e');
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   Future<void> _checkUserChange() async {
//     final userId = await _prefs.getUserId();

//     if (_lastUserId != null && _lastUserId != userId) {
//       // User changed - clear old data
//       print('🔄 User changed from $_lastUserId to $userId');
//       setState(() {
//         _profileData = null;
//         currentBalance = 0.0;
//         _displayBalance = 0.0;
//         recentActivities = [];
//         userImage = "";
//         userName = "";
//       });

//       // Reset shared balance provider for new user
//       BalanceProvider().clear();

//       // Clear currency preferences for new user
//       await _clearCurrencyPreferences();
//     }

//     _lastUserId = userId;
//     _currentUserId = userId;
//   }

//   // ============ API CALLS ============

//   Future<String?> getToken() async {
//     try {
//       final token = await _prefs.getAuthToken();
//       if (token != null) {
//         print('✅ Token found');
//       } else {
//         print('❌ No token found');
//       }
//       return token;
//     } catch (e) {
//       print('❌ Error getting token: $e');
//       return null;
//     }
//   }

//   Future<void> _fetchUserData() async {
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     print('👤 FETCHING USER PROFILE');
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

//     try {
//       final token = await getToken();
//       if (token == null) {
//         setState(() => isLoading = false);
//         return;
//       }

//       final dio = Dio();
//       final response = await dio.get(
//         'https://api.amejpays.com/v1/profile',
//         options: Options(
//           headers: {'Authorization': 'Bearer $token'},
//           sendTimeout: const Duration(seconds: 10),
//           receiveTimeout: const Duration(seconds: 10),
//         ),
//       );

//       print('📡 Response status: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final profile = ProfileModel.fromJson(response.data);
//         print(
//           '✅ Profile loaded - User: ${profile.author.fullName}, Balance: ${profile.coins}',
//         );

//         setState(() {
//           currentBalance = profile.coins;
//           // Only update display balance if it's not already set
//           if (_displayBalance == 0.0) {
//             _displayBalance = profile.coins;
//           }
//           userImage = profile.author.image;
//           userName = profile.author.getDisplayName();
//           notificationCount = profile.author.notificationCount;
//           buyRate = profile.rate.buy;
//           sellRate = profile.rate.sell;
//           isLoading = false;
//           isRefreshing = false;
//         });

//         // Push the latest balance into BalanceProvider so SendMoney
//         // can display the same dynamic "Available Balance" as Home.
//         BalanceProvider().setProfile(profile);
//         BalanceProvider().setCurrency(selectedCurrency, selectedCurrencySymbol);

//         // Save currency preferences after profile load
//         await _saveCurrencyPreferences();
//       } else {
//         print('❌ Profile fetch failed: ${response.statusCode}');
//         setState(() {
//           isLoading = false;
//           isRefreshing = false;
//         });
//       }
//     } catch (e) {
//       print('❌ Error fetching user data: $e');
//       setState(() {
//         isLoading = false;
//         isRefreshing = false;
//       });

//       // Show error snackbar
//       // if (mounted) {
//       //   ScaffoldMessenger.of(context).showSnackBar(
//       //     SnackBar(
//       //       content: Text('Failed to load profile: ${e.toString()}'),
//       //       backgroundColor: Colors.red,
//       //     ),
//       //   );
//       // }

//       if (mounted) {
//   Navigator.pushAndRemoveUntil(
//     context,
//     MaterialPageRoute(
//       builder: (_) =>  LoginScreen(),
//     ),
//     (route) => false,
//   );
// }
//     }
//   }

//   Future<void> _fetchTransactions() async {
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     print('📜 FETCHING TRANSACTIONS');
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

//     try {
//       final token = await getToken();
//       if (token == null) return;

//       final dio = Dio();
//       final response = await dio.get(
//         'https://api.amejpays.com/v1/transactions',
//         options: Options(
//           headers: {'Authorization': 'Bearer $token'},
//           sendTimeout: const Duration(seconds: 10),
//           receiveTimeout: const Duration(seconds: 10),
//         ),
//       );

//       print('📡 Response status: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final List<dynamic> transactions = response.data;
//         print('✅ ${transactions.length} transactions received');

//         final List<Activity> activities = [];

//         for (var tx in transactions) {
//           final amount = (tx['amount'] ?? 0).toDouble();
//           final direction = tx['direction'] ?? '';
//           final isPositive = direction == 'received' || direction == 'credit';
//           final dateStr = tx['date'] ?? '';
//           DateTime date = DateTime.parse(dateStr);
//           String formattedDate = _formatDate(date);

//           activities.add(
//             Activity(
//               image: tx['author']?['image'] ?? 'https://i.pravatar.cc/150',
//               title: tx['title'] ?? 'Transaction',
//               subtitle: formattedDate,
//               amount: isPositive ? amount : -amount,
//               isPositive: isPositive,
//             ),
//           );
//         }

//         setState(() {
//           recentActivities = activities;
//         });

//         print('✅ ${activities.length} transactions displayed');
//       } else {
//         print('❌ Transactions fetch failed: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Error fetching transactions: $e');
//     }
//   }

//   // ============ REFRESH ============

//   Future<void> _refreshData() async {
//     if (_refreshDebounce?.isActive ?? false) return;

//  _refreshDebounce = Timer( Duration(milliseconds: 500), () async {
//       setState(() {
//         isRefreshing = true;
//       });

//       try {
//         await Future.wait([_fetchUserData(), _fetchTransactions()]);

//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Data refreshed successfully'),
//               backgroundColor: Colors.green,
//               duration: Duration(seconds: 1),
//             ),
//           );
//         }
//       } catch (e) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Refresh failed: ${e.toString()}'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       } finally {
//         if (mounted) {
//           setState(() {
//             isRefreshing = false;
//           });
//         }
//       }
//     });
//   }

//   // ============ UI HELPERS ============

//   String _formatDate(DateTime date) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//  final yesterday = today.subtract( Duration(days: 1));
//     final txDate = DateTime(date.year, date.month, date.day);

//     if (txDate == today) {
//       return 'Today, ${_formatTime(date)}';
//     } else if (txDate == yesterday) {
//       return 'Yesterday, ${_formatTime(date)}';
//     } else {
//       return '${date.month}/${date.day}, ${_formatTime(date)}';
//     }
//   }

//   String _formatTime(DateTime date) {
//     return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
//   }

//   String _formatBalance(double balance) {
//     return balance.toStringAsFixed(balance.truncate() == balance ? 0 : 2);
//   }

//   String _getCurrencyFlag(String currencyCode) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == currencyCode,
//       orElse: () => currencies.first,
//     );
//     return currency.flag;
//   }

//   // ============ CONNECTIVITY ============

//   Future<void> _initConnectivity() async {
//     print('🌐 INITIALIZING CONNECTIVITY...');
//     try {
//       final result = await _connectivity.checkConnectivity();
//       _isConnected = result != ConnectivityResult.none;
//       print('📡 Initial connectivity: ${_isConnected ? "ONLINE" : "OFFLINE"}');

//       _connectivitySubscription = _connectivity.onConnectivityChanged.listen((
//         results,
//       ) {
//         final wasConnected = _isConnected;
//         _isConnected = results != ConnectivityResult.none;
//         print(
//           '📡 Connectivity changed: ${wasConnected ? "ONLINE" : "OFFLINE"} → ${_isConnected ? "ONLINE" : "OFFLINE"}',
//         );

//         if (!wasConnected && _isConnected) {
//           print('🔄 Connection restored! Refreshing data...');
//           _refreshData();
//         }
//       });
//     } catch (e) {
//       print('❌ Error initializing connectivity: $e');
//     }
//   }

//   // ============ UI BUILD ============

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);

//     print(
//       '🏗️ Building UI - Balance: ${currentBalance}, Transactions: ${recentActivities.length}',
//     );

//     return Scaffold(
//  backgroundColor: Color(0xffF4F5F7),
//       body: RefreshIndicator(
//         onRefresh: _refreshData,
//  color: Theme.of(context).colorScheme.primary,
//         child: CustomScrollView(
//  physics: AlwaysScrollableScrollPhysics(),
//           slivers: [
//             // Custom AppBar
//             SliverAppBar(
//               pinned: true,
//               floating: false,
              
//               elevation: 0,
//               leading: Container(
//                 margin: const EdgeInsets.only(left: 8),
//                 child: CircleAvatar(
//                   radius: 18,
//                   backgroundImage: userImage.isNotEmpty
//                       ? NetworkImage(userImage)
//                       : null,
//                   child: userImage.isEmpty
//                       ? Icon(Icons.person, size: 20, color: Colors.grey)
//                       : null,
//                 ),
//               ),
//               title: Row(
//                 children: [
//                   Image.asset(
//                     'assets/images/logo.png',
//                     height: 28,
//                     fit: BoxFit.contain,
//  errorBuilder: (context, error, stackTrace) => Text(
//                       "äPay",
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                       ),
//                     ),
//                   ),
//                   if (!_isConnected)
//                     Container(
//                       margin: const EdgeInsets.only(left: 8),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 6,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: const Text(
//                         "Offline",
//                         style: TextStyle(fontSize: 10, color: Colors.red),
//                       ),
//                     ),
//                 ],
//               ),
//               centerTitle: false,
//               actions: [
//                 // Currency Selector
//                 GestureDetector(
//                   onTap: () => _showCurrencySelectorDialog(context),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//  color: Theme.of(context).colorScheme.surfaceVariant,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           _getCurrencyFlag(selectedCurrency),
//  style: TextStyle(fontSize: 14),
//                         ),
//  SizedBox(width: 4),
//                         Text(
//                           selectedCurrency,
//  style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 13,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                         ),
//  Icon(
//                           Icons.arrow_drop_down,
//                           size: 18,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // QR Code Button
//                 IconButton(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => QRScannerScreen(),
//                       ),
//                     );
//                   },
//  icon: Icon(
//                     Icons.qr_code_2,
//                     color: Theme.of(context).colorScheme.primary,
//                     size: 22,
//                   ),
//                 ),
//                 // Notification Button
//                 Stack(
//                   children: [
//                     IconButton(
//                       onPressed: () {
//                         // Navigate to notifications screen
//                       },
//  icon: Icon(
//                         Icons.notifications_none,
//                         color: Theme.of(context).colorScheme.primary,
//                         size: 24,
//                       ),
//                     ),
//                     if (notificationCount > 0)
//                       Positioned(
//                         right: 4,
//                         top: 4,
//                         child: Container(
//                           width: 8,
//                           height: 8,
//                           decoration: const BoxDecoration(
//                             color: Colors.red,
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(width: 4),
//               ],
//             ),
//             // Body content
//             SliverPadding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               sliver: SliverList(
//                 delegate: SliverChildListDelegate([
//                   const SizedBox(height: 20),
//                   // Balance Card
//                   _buildBalanceCard(),
//                   const SizedBox(height: 24),
//                   // Action Buttons
//                   _buildActionButtons(),
//                   const SizedBox(height: 24),
//                   // Cashback Card
//                   _buildCashbackCard(),
//                   const SizedBox(height: 28),
//                   // Recent Activity Section
//                   _buildRecentActivitySection(),
//                   const SizedBox(height: 28),
//                   // Referral Card
//                   _buildReferralCard(),
//                   const SizedBox(height: 80),
//                 ]),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============ BALANCE CARD ============

//   Widget _buildBalanceCard() {
//     String displayBalance;
//     String displaySymbol;
//     String displayFlag;
//     bool isConverted = _displayBalance != currentBalance && _displayBalance > 0;

//     if (isConverted) {
//       displayBalance = _formatBalance(_displayBalance);
//       displaySymbol = _displayCurrencySymbol;
//       displayFlag = _getCurrencyFlag(_displayCurrency);
//     } else {
//       // Always show USD when not converted
//       displayBalance = _formatBalance(currentBalance);
//       displaySymbol = "\$";
//       displayFlag = "🇺🇸";
//     }

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(24),
//         gradient: const LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Color(0xff143C8F), Color(0xff246BFD)],
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.blue.withOpacity(0.2),
//             blurRadius: 12,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(
//                 Icons.account_balance_wallet_outlined,
//                 color: Colors.white70,
//                 size: 20,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 isConverted ? "Converted Balance" : "Total Balance",
//                 style: const TextStyle(
//                   color: Colors.white70,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               if (isConverted)
//                 Container(
//                   margin: const EdgeInsets.only(left: 8),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 6,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.green.withOpacity(0.3),
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   child: const Text(
//                     "CONVERTED",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 9,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           if (isLoading && currentBalance == 0)
//             const SizedBox(
//               width: 20,
//               height: 20,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: Colors.white,
//               ),
//             )
//           else
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Text(displayFlag, style: const TextStyle(fontSize: 28)),
//                     const SizedBox(width: 12),
//                     Text(
//                       "$displaySymbol $displayBalance",
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 36,
//                         fontWeight: FontWeight.bold,
//                         letterSpacing: 1,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           const SizedBox(height: 20),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   _buildCurrencyInfo(
//                     "USD",
//                     "\$ ${_formatBalance(currentBalance)}",
//                   ),

//                   const SizedBox(width: 24),
//                   _buildCurrencyInfo(
//                     "BTC",
//                     "${_formatBalance(currentBalance * 0.000015)} BTC",
//                   ),
//                 ],
//               ),
//               Material(
//                 color: Colors.transparent,
//                 child: InkWell(
//                   onTap: () {
//                     // Reset to USD when adding funds
//                     _resetToUSD();
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
// builder: (context) => LoadFundsScreen(),
//                       ),
//                     );
//                   },
//                   borderRadius: BorderRadius.circular(12),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 8,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white24,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.add, color: Colors.white, size: 16),
//                         SizedBox(width: 4),
//                         Text(
//                           "Add",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCurrencyInfo(String title, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             color: Colors.white70,
//             fontSize: 11,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ],
//     );
//   }

//   // ============ ACTION BUTTONS ============

//   Widget _buildActionButtons() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         _buildActionButton(
//           icon: Icons.arrow_upward,
//           title: "Send",
//  color: Theme.of(context).colorScheme.primary,
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => SendMoneyScreen()),
//             );
//           },
//         ),
//         _buildActionButton(
//           icon: Icons.arrow_downward,
//           title: "Request",
//           color: const Color(0xff00A86B),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => RequestsScreen()),
//             );
//           },
//         ),
//         _buildActionButton(
//           icon: Icons.currency_exchange,
//           title: "Exchange",
//           color: const Color(0xffFF6B35),
//           onTap: () {
//             showDialog(
//               context: context,
//               barrierDismissible: true,
//               builder: (BuildContext context) {
//                 return CurrencyExchangeDialog(
//                   title: "Currency Exchange",
//                   walletBalance: currentBalance,
//                   onBalanceUpdated: _updateBalance,
//                 );
//               },
//             );
//           },
//         ),
//         _buildActionButton(
//           icon: Icons.more_horiz,
//           title: "More",
//           color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
//           onTap: () {
//             // Show more options
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton({
//     required IconData icon,
//     required String title,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(18),
//       child: Padding(
//         padding: const EdgeInsets.all(4.0),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 56,
//               height: 56,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(18),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Icon(icon, color: color, size: 24),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               title,
//               style: const TextStyle(
//                 color: Color(0xff4B5563),
//                 fontWeight: FontWeight.w500,
//                 fontSize: 12,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============ CASHBACK CARD ============

//   Widget _buildCashbackCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: const Color(0xff172033),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "🎉 Get 5% Cashback",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//               SizedBox(height: 4),
//               Text(
//                 "On all international transfers",
//                 style: TextStyle(color: Colors.white70, fontSize: 12),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xffFF1744), Color(0xffD50000)],
//               ),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Text(
//               "Claim Now →",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ RECENT ACTIVITY ============

//   Widget _buildRecentActivitySection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               "Recent Activity",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xff1E293B),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 // Navigate to full transaction history
//               },
//               style: TextButton.styleFrom(
//  foregroundColor: Theme.of(context).colorScheme.primary,
//               ),
//               child: const Text(
//                 "See All",
//                 style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.03),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: isLoading && recentActivities.isEmpty
//               ? const Padding(
//                   padding: EdgeInsets.all(40),
//                   child: Center(child: CircularProgressIndicator()),
//                 )
//               : recentActivities.isEmpty
//               ? const Padding(
//                   padding: EdgeInsets.all(40),
//                   child: Center(
//                     child: Column(
//                       children: [
//                         Icon(Icons.history, size: 48, color: Colors.grey),
//                         SizedBox(height: 12),
//                         Text(
//                           "No recent transactions",
//                           style: TextStyle(color: Colors.grey),
//                         ),
//                       ],
//                     ),
//                   ),
//                 )
//               : Column(
//                   children: recentActivities.take(5).map((activity) {
//                     return ActivityTile(
//                       image: activity.image,
//                       title: activity.title,
//                       subtitle: activity.subtitle,
//                       amount: activity.isPositive
//                           // ? "+${selectedCurrencySymbol}${_formatBalance(activity.amount)}"
//                           // : "-${selectedCurrencySymbol}${_formatBalance(activity.amount.abs())}",
//                           ? "+\$${_formatBalance(activity.amount)}"
//                           : "-\$${_formatBalance(activity.amount.abs())}",
//                       isPositive: activity.isPositive,
//                     );
//                   }).toList(),
//                 ),
//         ),
//       ],
//     );
//   }

//   // ============ REFERRAL CARD ============

//   Widget _buildReferralCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: const Color(0xffFEF2F2),
//         border: Border.all(color: const Color(0xffFECACA), width: 1),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.people_alt, color: Color(0xffDC2626), size: 20),
//                   SizedBox(width: 8),
//                   Text(
//                     "Invite Friends!",
//                     style: TextStyle(
//                       color: Color(0xffDC2626),
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 4),
//               Text(
//                 "Get \$10 for every referral",
//                 style: TextStyle(color: Color(0xff7F8C8D), fontSize: 12),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//             decoration: BoxDecoration(
//               color: const Color(0xffDC2626),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Text(
//               "Invite Now",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ CURRENCY SELECTOR ============

//   void _showCurrencySelectorDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (BuildContext context) {
//         return CurrencyExchangeDialog(
//           title: "Select Currency",
//           walletBalance: currentBalance,
//           onBalanceUpdated: (amount, currency, symbol) {
//             // Update both the display balance AND the selected currency
//             _updateBalance(amount, currency, symbol);
//             _updateSelectedCurrency(currency, symbol);
//           },
//         );
//       },
//     );
//   }

//   // ============ CURRENCY LIST ============

//   final List<Currency> currencies = [
//     Currency(
//       code: "USD",
//       name: "US Dollar",
//       symbol: "\$",
//       rate: 1.00,
//       flag: "🇺🇸",
//     ),
//     Currency(code: "EUR", name: "Euro", symbol: "€", rate: 0.92, flag: "🇪🇺"),
//     Currency(
//       code: "GBP",
//       name: "British Pound",
//       symbol: "£",
//       rate: 0.79,
//       flag: "🇬🇧",
//     ),
//     Currency(
//       code: "JPY",
//       name: "Japanese Yen",
//       symbol: "¥",
//       rate: 149.50,
//       flag: "🇯🇵",
//     ),
//     Currency(
//       code: "INR",
//       name: "Indian Rupee",
//       symbol: "₹",
//       rate: 83.25,
//       flag: "🇮🇳",
//     ),
//     Currency(
//       code: "CAD",
//       name: "Canadian Dollar",
//       symbol: "C\$",
//       rate: 1.36,
//       flag: "🇨🇦",
//     ),
//     Currency(
//       code: "AUD",
//       name: "Australian Dollar",
//       symbol: "A\$",
//       rate: 1.52,
//       flag: "🇦🇺",
//     ),
//     Currency(
//       code: "CHF",
//       name: "Swiss Franc",
//       symbol: "CHF",
//       rate: 0.89,
//       flag: "🇨🇭",
//     ),
//     Currency(
//       code: "CNY",
//       name: "Chinese Yuan",
//       symbol: "¥",
//       rate: 7.19,
//       flag: "🇨🇳",
//     ),
//     Currency(
//       code: "KRW",
//       name: "South Korean Won",
//       symbol: "₩",
//       rate: 1335.00,
//       flag: "🇰🇷",
//     ),
//     Currency(
//       code: "SGD",
//       name: "Singapore Dollar",
//       symbol: "S\$",
//       rate: 1.34,
//       flag: "🇸🇬",
//     ),
//     Currency(
//       code: "MYR",
//       name: "Malaysian Ringgit",
//       symbol: "RM",
//       rate: 4.72,
//       flag: "🇲🇾",
//     ),
//     Currency(
//       code: "IDR",
//       name: "Indonesian Rupiah",
//       symbol: "Rp",
//       rate: 15650.00,
//       flag: "🇮🇩",
//     ),
//     Currency(
//       code: "PHP",
//       name: "Philippine Peso",
//       symbol: "₱",
//       rate: 56.20,
//       flag: "🇵🇭",
//     ),
//     Currency(
//       code: "VND",
//       name: "Vietnamese Dong",
//       symbol: "₫",
//       rate: 24600.00,
//       flag: "🇻🇳",
//     ),
//     Currency(
//       code: "THB",
//       name: "Thai Baht",
//       symbol: "฿",
//       rate: 35.80,
//       flag: "🇹🇭",
//     ),
//     Currency(
//       code: "AED",
//       name: "UAE Dirham",
//       symbol: "د.إ",
//       rate: 3.67,
//       flag: "🇦🇪",
//     ),
//     Currency(
//       code: "SAR",
//       name: "Saudi Riyal",
//       symbol: "﷼",
//       rate: 3.75,
//       flag: "🇸🇦",
//     ),
//     Currency(
//       code: "TRY",
//       name: "Turkish Lira",
//       symbol: "₺",
//       rate: 30.20,
//       flag: "🇹🇷",
//     ),
//     Currency(
//       code: "RUB",
//       name: "Russian Ruble",
//       symbol: "₽",
//       rate: 91.50,
//       flag: "🇷🇺",
//     ),
//     Currency(
//       code: "BRL",
//       name: "Brazilian Real",
//       symbol: "R\$",
//       rate: 5.05,
//       flag: "🇧🇷",
//     ),
//     Currency(
//       code: "MXN",
//       name: "Mexican Peso",
//       symbol: "\$",
//       rate: 17.15,
//       flag: "🇲🇽",
//     ),
//     Currency(
//       code: "ZAR",
//       name: "South African Rand",
//       symbol: "R",
//       rate: 18.80,
//       flag: "🇿🇦",
//     ),
//     Currency(
//       code: "NGN",
//       name: "Nigerian Naira",
//       symbol: "₦",
//       rate: 1510.00,
//       flag: "🇳🇬",
//     ),
//     Currency(
//       code: "PKR",
//       name: "Pakistani Rupee",
//       symbol: "₨",
//       rate: 279.50,
//       flag: "🇵🇰",
//     ),
//     Currency(
//       code: "BDT",
//       name: "Bangladeshi Taka",
//       symbol: "৳",
//       rate: 109.80,
//       flag: "🇧🇩",
//     ),
//     Currency(
//       code: "LKR",
//       name: "Sri Lankan Rupee",
//       symbol: "Rs",
//       rate: 322.00,
//       flag: "🇱🇰",
//     ),
//     Currency(
//       code: "NPR",
//       name: "Nepalese Rupee",
//       symbol: "Rs",
//       rate: 133.20,
//       flag: "🇳🇵",
//     ),
//   ];
// }

// // ============ ACTIVITY TILE WIDGET ============

// class ActivityTile extends StatelessWidget {
//   final String image;
//   final String title;
//   final String subtitle;
//   final String amount;
//   final bool isPositive;

//   const ActivityTile({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.subtitle,
//     required this.amount,
//     required this.isPositive,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 22,
//  backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
//             backgroundImage: NetworkImage(image),
//             onBackgroundImageError: (_, __) {},
//             child: image.isEmpty
//                 ? Icon(Icons.person, size: 22, color: Colors.grey)
//                 : null,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Color(0xff1E293B),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   subtitle,
//                   style: const TextStyle(
//                     color: Color(0xff94A3B8),
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Text(
//             amount,
//             style: TextStyle(
//               fontWeight: FontWeight.w700,
//               fontSize: 16,
//               color: isPositive
//                   ? const Color(0xff10B981)
//                   : const Color(0xff1E293B),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Activity model for recent transactions
// class Activity {
//   final String image;
//   final String title;
//   final String subtitle;
//   final double amount;
//   final bool isPositive;

//   Activity({
//     required this.image,
//     required this.title,
//     required this.subtitle,
//     required this.amount,
//     required this.isPositive,
//   });
// }

// // Currency model
// class Currency {
//   final String code;
//   final String name;
//   final String symbol;
//   final double rate;
//   final String flag;

//   Currency({
//     required this.code,
//     required this.name,
//     required this.symbol,
//     required this.rate,
//     required this.flag,
//   });
// }






















// // lib/view/navigation_screens/wallet_home_screen.dart
// import 'package:apay/model/profile_model.dart';
// import 'package:apay/provider/balance_provider.dart';
// import 'package:apay/service/shared_preference.dart';

// import 'package:apay/view/currency/currency_exchange_dialog.dart';
// import 'package:apay/view/login_screen.dart';
// import 'package:apay/view/payment/load_fund.dart';
// import 'package:apay/view/payment/payment_request.dart';
// import 'package:apay/view/payment/qrScanner.dart';
// import 'package:apay/view/payment/send_money.dart';
// import 'package:flutter/material.dart';
// import 'package:dio/dio.dart';
// import 'package:connectivity_plus/connectivity_plus.dart';
// import 'dart:async';

// class WalletHomeScreen extends StatefulWidget {
//   WalletHomeScreen({super.key});

//   @override
//   State<WalletHomeScreen> createState() => _WalletHomeScreenState();
// }

// class _WalletHomeScreenState extends State<WalletHomeScreen>
//     with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
//   @override
//   bool get wantKeepAlive => true;

//   // ============ SERVICES ============
//   final PreferencesService _prefs = PreferencesService();

//   // ============ STATE VARIABLES ============
//   String selectedCurrency = "USD";
//   String selectedCurrencySymbol = "\$";
//   double currentBalance = 0.0;
//   bool isLoading = true;
//   bool isRefreshing = false;
//   String userImage = "";
//   String userName = "";
//   int notificationCount = 0;
//   List<Activity> recentActivities = [];
//   int buyRate = 0;
//   int sellRate = 0;

//   // Display variables for converted balance
//   String _displayCurrency = "USD";
//   String _displayCurrencySymbol = "\$";
//   double _displayBalance = 0.0;

//   ProfileModel? _profileData;

//   // Connectivity
//   final Connectivity _connectivity = Connectivity();
//   late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
//   bool _isConnected = true;

//   // Debounce for refresh
//   Timer? _refreshDebounce;

//   // User tracking
//   String? _currentUserId;
//   String? _lastUserId;

//   // Balance listener
//   VoidCallback? _balanceListener;

//   // ============ CURRENCY MANAGEMENT ============

//   // Constants for SharedPreferences keys
//   static const String _prefSelectedCurrency = 'selected_currency';
//   static const String _prefSelectedCurrencySymbol = 'selected_currency_symbol';
//   static const String _prefDisplayCurrency = 'display_currency';
//   static const String _prefDisplayCurrencySymbol = 'display_currency_symbol';
//   static const String _prefDisplayBalance = 'display_balance';

//   // Load saved currency preferences
//   Future<void> _loadCurrencyPreferences() async {
//     try {
//       final savedCurrency = await _prefs.getString(_prefSelectedCurrency);
//       final savedSymbol = await _prefs.getString(_prefSelectedCurrencySymbol);
//       final savedDisplayCurrency = await _prefs.getString(_prefDisplayCurrency);
//       final savedDisplaySymbol = await _prefs.getString(
//         _prefDisplayCurrencySymbol,
//       );
//       final savedDisplayBalance = await _prefs.getDouble(_prefDisplayBalance);

//       setState(() {
//         if (savedCurrency != null) {
//           selectedCurrency = savedCurrency;
//         }
//         if (savedSymbol != null) {
//           selectedCurrencySymbol = savedSymbol;
//         }
//         if (savedDisplayCurrency != null) {
//           _displayCurrency = savedDisplayCurrency;
//         }
//         if (savedDisplaySymbol != null) {
//           _displayCurrencySymbol = savedDisplaySymbol;
//         }
//         if (savedDisplayBalance != null) {
//           _displayBalance = savedDisplayBalance;
//         }
//       });

//       print('✅ Loaded currency preferences: $selectedCurrency');
//     } catch (e) {
//       print('❌ Error loading currency preferences: $e');
//     }
//   }

//   // Save currency preferences
//   Future<void> _saveCurrencyPreferences() async {
//     try {
//       await _prefs.setString(_prefSelectedCurrency, selectedCurrency);
//       await _prefs.setString(
//         _prefSelectedCurrencySymbol,
//         selectedCurrencySymbol,
//       );
//       await _prefs.setString(_prefDisplayCurrency, _displayCurrency);
//       await _prefs.setString(
//         _prefDisplayCurrencySymbol,
//         _displayCurrencySymbol,
//       );
//       await _prefs.setDouble(_prefDisplayBalance, _displayBalance);

//       print('✅ Saved currency preferences: $selectedCurrency');
//     } catch (e) {
//       print('❌ Error saving currency preferences: $e');
//     }
//   }

//   // Clear currency preferences (when user logs out)
//   Future<void> _clearCurrencyPreferences() async {
//     try {
//       await _prefs.remove(_prefSelectedCurrency);
//       await _prefs.remove(_prefSelectedCurrencySymbol);
//       await _prefs.remove(_prefDisplayCurrency);
//       await _prefs.remove(_prefDisplayCurrencySymbol);
//       await _prefs.remove(_prefDisplayBalance);

//       // Reset to USD
//       _resetToUSD();

//       print('✅ Cleared currency preferences');
//     } catch (e) {
//       print('❌ Error clearing currency preferences: $e');
//     }
//   }

//   // Reset to USD
//   void _resetToUSD() {
//     setState(() {
//       _displayBalance = currentBalance;
//       _displayCurrency = "USD";
//       _displayCurrencySymbol = "\$";
//       selectedCurrency = "USD";
//       selectedCurrencySymbol = "\$";
//     });
//     _saveCurrencyPreferences();
//     print('🔄 Reset currency to USD');
//   }

//   // Update selected currency
//   void _updateSelectedCurrency(String currencyCode, String symbol) {
//     setState(() {
//       selectedCurrency = currencyCode;
//       selectedCurrencySymbol = symbol;
//     });
//     BalanceProvider().setCurrency(currencyCode, symbol);
//     BalanceProvider().setSelectedCurrency(currencyCode, symbol);
//     _saveCurrencyPreferences();
//   }

//   // Update display balance and currency
//   void _updateBalance(double amount, String currency, String symbol) {
//     setState(() {
//       _displayBalance = amount;
//       _displayCurrency = currency;
//       _displayCurrencySymbol = symbol;
//       currentBalance = amount;
//     });
//     BalanceProvider().setBalance(amount);
//     BalanceProvider().setCurrency(currency, symbol);
//     BalanceProvider().setSelectedCurrency(currency, symbol);
//     _saveCurrencyPreferences();
//   }

//   // ============ BALANCE CHANGE LISTENER ============
  
//   void _onBalanceChanged() {
//     final provider = BalanceProvider();
//     final newBalance = provider.balance;
//     final currency = provider.currency;
//     final symbol = provider.currencySymbol;
//     final selectedCurr = provider.selectedCurrency;
//     final selectedSym = provider.selectedCurrencySymbol;

//     print('📢 Balance changed in provider: $newBalance $currency');

//     if (mounted) {
//       setState(() {
//         currentBalance = newBalance;
//         _displayBalance = newBalance;
//         _displayCurrency = currency.isNotEmpty ? currency : "USD";
//         _displayCurrencySymbol = symbol.isNotEmpty ? symbol : "\$";
//         selectedCurrency = selectedCurr.isNotEmpty ? selectedCurr : "USD";
//         selectedCurrencySymbol = selectedSym.isNotEmpty ? selectedSym : "\$";
//       });

//       // Save updated preferences
//       _saveCurrencyPreferences();
      
//       // Refresh transactions to show new activity
//       _fetchTransactions();
//     }
//   }

//   // ============ INIT ============

//   @override
//   void initState() {
//     super.initState();
//     WidgetsBinding.instance.addObserver(this);
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     print('🏠 WalletHomeScreen - INIT STATE');
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
//     // Setup balance listener
//     _balanceListener = _onBalanceChanged;
//     BalanceProvider().addListener(_balanceListener!);
    
//     _initConnectivity();
//     _loadUserData();
//   }

//   @override
//   void dispose() {
//     // Remove listener
//     if (_balanceListener != null) {
//       BalanceProvider().removeListener(_balanceListener!);
//     }
//     _refreshDebounce?.cancel();
//     _connectivitySubscription.cancel();
//     WidgetsBinding.instance.removeObserver(this);
//     super.dispose();
//   }

//   // ============ DATA LOADING ============

//   Future<void> _loadUserData() async {
//     try {
//       // Check if user changed
//       await _checkUserChange();

//       setState(() {
//         isLoading = true;
//       });

//       // Load saved currency preferences first
//       await _loadCurrencyPreferences();

//       // Fetch fresh data from API
//       await Future.wait([_fetchUserData(), _fetchTransactions()]);

//       setState(() {
//         isLoading = false;
//       });

//       print('✅ All data loaded successfully');
//     } catch (e) {
//       print('❌ Error loading user data: $e');
//       setState(() {
//         isLoading = false;
//       });
//     }
//   }

//   Future<void> _checkUserChange() async {
//     final userId = await _prefs.getUserId();

//     if (_lastUserId != null && _lastUserId != userId) {
//       // User changed - clear old data
//       print('🔄 User changed from $_lastUserId to $userId');
//       setState(() {
//         _profileData = null;
//         currentBalance = 0.0;
//         _displayBalance = 0.0;
//         recentActivities = [];
//         userImage = "";
//         userName = "";
//       });

//       // Reset shared balance provider for new user
//       BalanceProvider().clear();

//       // Clear currency preferences for new user
//       await _clearCurrencyPreferences();
//     }

//     _lastUserId = userId;
//     _currentUserId = userId;
//   }

//   // ============ API CALLS ============

//   Future<String?> getToken() async {
//     try {
//       final token = await _prefs.getAuthToken();
//       if (token != null) {
//         print('✅ Token found');
//       } else {
//         print('❌ No token found');
//       }
//       return token;
//     } catch (e) {
//       print('❌ Error getting token: $e');
//       return null;
//     }
//   }

//   Future<void> _fetchUserData() async {
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     print('👤 FETCHING USER PROFILE');
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

//     try {
//       final token = await getToken();
//       if (token == null) {
//         setState(() => isLoading = false);
//         return;
//       }

//       final dio = Dio();
//       final response = await dio.get(
//         'https://api.amejpays.com/v1/profile',
//         options: Options(
//           headers: {'Authorization': 'Bearer $token'},
//           sendTimeout: const Duration(seconds: 10),
//           receiveTimeout: const Duration(seconds: 10),
//         ),
//       );

//       print('📡 Response status: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final profile = ProfileModel.fromJson(response.data);
//         print(
//           '✅ Profile loaded - User: ${profile.author.fullName}, Balance: ${profile.coins}',
//         );

//         setState(() {
//           currentBalance = profile.coins;
//           // Only update display balance if it's not already set
//           if (_displayBalance == 0.0) {
//             _displayBalance = profile.coins;
//           }
//           userImage = profile.author.image;
//           userName = profile.author.getDisplayName();
//           notificationCount = profile.author.notificationCount;
//           buyRate = profile.rate.buy;
//           sellRate = profile.rate.sell;
//           isLoading = false;
//           isRefreshing = false;
//         });

//         // Push the latest balance into BalanceProvider so SendMoney
//         // can display the same dynamic "Available Balance" as Home.
//         BalanceProvider().setProfile(profile);
//         BalanceProvider().setCurrency(selectedCurrency, selectedCurrencySymbol);
//         BalanceProvider().setSelectedCurrency(selectedCurrency, selectedCurrencySymbol);

//         // Save currency preferences after profile load
//         await _saveCurrencyPreferences();
//       } else {
//         print('❌ Profile fetch failed: ${response.statusCode}');
//         setState(() {
//           isLoading = false;
//           isRefreshing = false;
//         });
//       }
//     } catch (e) {
//       print('❌ Error fetching user data: $e');
//       setState(() {
//         isLoading = false;
//         isRefreshing = false;
//       });

//       if (mounted) {
//         Navigator.pushAndRemoveUntil(
//           context,
//           MaterialPageRoute(
//             builder: (_) => LoginScreen(),
//           ),
//           (route) => false,
//         );
//       }
//     }
//   }

//   Future<void> _fetchTransactions() async {
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
//     print('📜 FETCHING TRANSACTIONS');
//     print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

//     try {
//       final token = await getToken();
//       if (token == null) return;

//       final dio = Dio();
//       final response = await dio.get(
//         'https://api.amejpays.com/v1/transactions',
//         options: Options(
//           headers: {'Authorization': 'Bearer $token'},
//           sendTimeout: const Duration(seconds: 10),
//           receiveTimeout: const Duration(seconds: 10),
//         ),
//       );

//       print('📡 Response status: ${response.statusCode}');

//       if (response.statusCode == 200) {
//         final List<dynamic> transactions = response.data;
//         print('✅ ${transactions.length} transactions received');

//         final List<Activity> activities = [];

//         for (var tx in transactions) {
//           final amount = (tx['amount'] ?? 0).toDouble();
//           final direction = tx['direction'] ?? '';
//           final isPositive = direction == 'received' || direction == 'credit';
//           final dateStr = tx['date'] ?? '';
//           DateTime date = DateTime.parse(dateStr);
//           String formattedDate = _formatDate(date);

//           activities.add(
//             Activity(
//               image: tx['author']?['image'] ?? 'https://i.pravatar.cc/150',
//               title: tx['title'] ?? 'Transaction',
//               subtitle: formattedDate,
//               amount: isPositive ? amount : -amount,
//               isPositive: isPositive,
//             ),
//           );
//         }

//         setState(() {
//           recentActivities = activities;
//         });

//         print('✅ ${activities.length} transactions displayed');
//       } else {
//         print('❌ Transactions fetch failed: ${response.statusCode}');
//       }
//     } catch (e) {
//       print('❌ Error fetching transactions: $e');
//     }
//   }

//   // ============ REFRESH ============

//   Future<void> _refreshData() async {
//     if (_refreshDebounce?.isActive ?? false) return;

//     _refreshDebounce = Timer(Duration(milliseconds: 500), () async {
//       setState(() {
//         isRefreshing = true;
//       });

//       try {
//         await Future.wait([_fetchUserData(), _fetchTransactions()]);

//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             const SnackBar(
//               content: Text('Data refreshed successfully'),
//               backgroundColor: Colors.green,
//               duration: Duration(seconds: 1),
//             ),
//           );
//         }
//       } catch (e) {
//         if (mounted) {
//           ScaffoldMessenger.of(context).showSnackBar(
//             SnackBar(
//               content: Text('Refresh failed: ${e.toString()}'),
//               backgroundColor: Colors.red,
//             ),
//           );
//         }
//       } finally {
//         if (mounted) {
//           setState(() {
//             isRefreshing = false;
//           });
//         }
//       }
//     });
//   }

//   // ============ UI HELPERS ============

//   String _formatDate(DateTime date) {
//     final now = DateTime.now();
//     final today = DateTime(now.year, now.month, now.day);
//     final yesterday = today.subtract(Duration(days: 1));
//     final txDate = DateTime(date.year, date.month, date.day);

//     if (txDate == today) {
//       return 'Today, ${_formatTime(date)}';
//     } else if (txDate == yesterday) {
//       return 'Yesterday, ${_formatTime(date)}';
//     } else {
//       return '${date.month}/${date.day}, ${_formatTime(date)}';
//     }
//   }

//   String _formatTime(DateTime date) {
//     return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
//   }

//   String _formatBalance(double balance) {
//     return balance.toStringAsFixed(balance.truncate() == balance ? 0 : 2);
//   }

//   String _getCurrencyFlag(String currencyCode) {
//     final currency = currencies.firstWhere(
//       (c) => c.code == currencyCode,
//       orElse: () => currencies.first,
//     );
//     return currency.flag;
//   }

//   // ============ CONNECTIVITY ============

//   Future<void> _initConnectivity() async {
//     print('🌐 INITIALIZING CONNECTIVITY...');
//     try {
//       final result = await _connectivity.checkConnectivity();
//       _isConnected = result != ConnectivityResult.none;
//       print('📡 Initial connectivity: ${_isConnected ? "ONLINE" : "OFFLINE"}');

//       _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
//         (results) {
//           final wasConnected = _isConnected;
//           _isConnected = results != ConnectivityResult.none;
//           print(
//             '📡 Connectivity changed: ${wasConnected ? "ONLINE" : "OFFLINE"} → ${_isConnected ? "ONLINE" : "OFFLINE"}',
//           );

//           if (!wasConnected && _isConnected) {
//             print('🔄 Connection restored! Refreshing data...');
//             _refreshData();
//           }
//         },
//       );
//     } catch (e) {
//       print('❌ Error initializing connectivity: $e');
//     }
//   }

//   // ============ UI BUILD ============

//   @override
//   Widget build(BuildContext context) {
//     super.build(context);

//     print(
//       '🏗️ Building UI - Balance: ${currentBalance}, Transactions: ${recentActivities.length}',
//     );

//     return Scaffold(
//       backgroundColor: Color(0xffF4F5F7),
//       body: RefreshIndicator(
//         onRefresh: _refreshData,
//         color: Theme.of(context).colorScheme.primary,
//         child: CustomScrollView(
//           physics: AlwaysScrollableScrollPhysics(),
//           slivers: [
//             // Custom AppBar
//             SliverAppBar(
//               pinned: true,
//               floating: false,
//               elevation: 0,
//               leading: Container(
//                 margin: const EdgeInsets.only(left: 8),
//                 child: CircleAvatar(
//                   radius: 18,
//                   backgroundImage: userImage.isNotEmpty
//                       ? NetworkImage(userImage)
//                       : null,
//                   child: userImage.isEmpty
//                       ? Icon(Icons.person, size: 20, color: Colors.grey)
//                       : null,
//                 ),
//               ),
//               title: Row(
//                 children: [
//                   Image.asset(
//                     'assets/images/logo.png',
//                     height: 28,
//                     fit: BoxFit.contain,
//                     errorBuilder: (context, error, stackTrace) => Text(
//                       "äPay",
//                       style: TextStyle(
//                         fontSize: 20,
//                         fontWeight: FontWeight.bold,
//                         color: Theme.of(context).textTheme.bodyMedium?.color,
//                       ),
//                     ),
//                   ),
//                   if (!_isConnected)
//                     Container(
//                       margin: const EdgeInsets.only(left: 8),
//                       padding: const EdgeInsets.symmetric(
//                         horizontal: 6,
//                         vertical: 2,
//                       ),
//                       decoration: BoxDecoration(
//                         color: Colors.red.withOpacity(0.1),
//                         borderRadius: BorderRadius.circular(4),
//                       ),
//                       child: const Text(
//                         "Offline",
//                         style: TextStyle(fontSize: 10, color: Colors.red),
//                       ),
//                     ),
//                 ],
//               ),
//               centerTitle: false,
//               actions: [
//                 // Currency Selector
//                 GestureDetector(
//                   onTap: () => _showCurrencySelectorDialog(context),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 10,
//                       vertical: 6,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Theme.of(context).colorScheme.surfaceVariant,
//                       borderRadius: BorderRadius.circular(20),
//                     ),
//                     child: Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Text(
//                           _getCurrencyFlag(selectedCurrency),
//                           style: TextStyle(fontSize: 14),
//                         ),
//                         SizedBox(width: 4),
//                         Text(
//                           selectedCurrency,
//                           style: TextStyle(
//                             fontWeight: FontWeight.w600,
//                             fontSize: 13,
//                             color: Theme.of(context).colorScheme.primary,
//                           ),
//                         ),
//                         Icon(
//                           Icons.arrow_drop_down,
//                           size: 18,
//                           color: Theme.of(context).colorScheme.primary,
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//                 const SizedBox(width: 8),
//                 // QR Code Button
//                 IconButton(
//                   onPressed: () {
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => QRScannerScreen(),
//                       ),
//                     );
//                   },
//                   icon: Icon(
//                     Icons.qr_code_2,
//                     color: Theme.of(context).colorScheme.primary,
//                     size: 22,
//                   ),
//                 ),
//                 // Notification Button
//                 Stack(
//                   children: [
//                     IconButton(
//                       onPressed: () {
//                         // Navigate to notifications screen
//                       },
//                       icon: Icon(
//                         Icons.notifications_none,
//                         color: Theme.of(context).colorScheme.primary,
//                         size: 24,
//                       ),
//                     ),
//                     if (notificationCount > 0)
//                       Positioned(
//                         right: 4,
//                         top: 4,
//                         child: Container(
//                           width: 8,
//                           height: 8,
//                           decoration: const BoxDecoration(
//                             color: Colors.red,
//                             shape: BoxShape.circle,
//                           ),
//                         ),
//                       ),
//                   ],
//                 ),
//                 const SizedBox(width: 4),
//               ],
//             ),
//             // Body content
//             SliverPadding(
//               padding: const EdgeInsets.symmetric(horizontal: 20),
//               sliver: SliverList(
//                 delegate: SliverChildListDelegate([
//                   const SizedBox(height: 20),
//                   // Balance Card
//                   _buildBalanceCard(),
//                   const SizedBox(height: 24),
//                   // Action Buttons
//                   _buildActionButtons(),
//                   const SizedBox(height: 24),
//                   // Cashback Card
//                   _buildCashbackCard(),
//                   const SizedBox(height: 28),
//                   // Recent Activity Section
//                   _buildRecentActivitySection(),
//                   const SizedBox(height: 28),
//                   // Referral Card
//                   _buildReferralCard(),
//                   const SizedBox(height: 80),
//                 ]),
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============ BALANCE CARD ============

//   Widget _buildBalanceCard() {
//     String displayBalance;
//     String displaySymbol;
//     String displayFlag;
//     bool isConverted = _displayBalance != currentBalance && _displayBalance > 0;

//     if (isConverted) {
//       displayBalance = _formatBalance(_displayBalance);
//       displaySymbol = _displayCurrencySymbol;
//       displayFlag = _getCurrencyFlag(_displayCurrency);
//     } else {
//       // Always show USD when not converted
//       displayBalance = _formatBalance(currentBalance);
//       displaySymbol = "\$";
//       displayFlag = "🇺🇸";
//     }

//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(20),
//       decoration: BoxDecoration(
//         borderRadius: BorderRadius.circular(24),
//         gradient: const LinearGradient(
//           begin: Alignment.topLeft,
//           end: Alignment.bottomRight,
//           colors: [Color(0xff143C8F), Color(0xff246BFD)],
//         ),
//         boxShadow: [
//           BoxShadow(
//             color: Colors.blue.withOpacity(0.2),
//             blurRadius: 12,
//             offset: const Offset(0, 6),
//           ),
//         ],
//       ),
//       child: Column(
//         crossAxisAlignment: CrossAxisAlignment.start,
//         children: [
//           Row(
//             children: [
//               const Icon(
//                 Icons.account_balance_wallet_outlined,
//                 color: Colors.white70,
//                 size: 20,
//               ),
//               const SizedBox(width: 8),
//               Text(
//                 isConverted ? "Converted Balance" : "Total Balance",
//                 style: const TextStyle(
//                   color: Colors.white70,
//                   fontSize: 14,
//                   fontWeight: FontWeight.w500,
//                 ),
//               ),
//               if (isConverted)
//                 Container(
//                   margin: const EdgeInsets.only(left: 8),
//                   padding: const EdgeInsets.symmetric(
//                     horizontal: 6,
//                     vertical: 2,
//                   ),
//                   decoration: BoxDecoration(
//                     color: Colors.green.withOpacity(0.3),
//                     borderRadius: BorderRadius.circular(4),
//                   ),
//                   child: const Text(
//                     "CONVERTED",
//                     style: TextStyle(
//                       color: Colors.white,
//                       fontSize: 9,
//                       fontWeight: FontWeight.bold,
//                     ),
//                   ),
//                 ),
//             ],
//           ),
//           const SizedBox(height: 12),
//           if (isLoading && currentBalance == 0)
//             const SizedBox(
//               width: 20,
//               height: 20,
//               child: CircularProgressIndicator(
//                 strokeWidth: 2,
//                 color: Colors.white,
//               ),
//             )
//           else
//             Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Row(
//                   children: [
//                     Text(displayFlag, style: const TextStyle(fontSize: 28)),
//                     const SizedBox(width: 12),
//                     Text(
//                       "$displaySymbol $displayBalance",
//                       style: const TextStyle(
//                         color: Colors.white,
//                         fontSize: 36,
//                         fontWeight: FontWeight.bold,
//                         letterSpacing: 1,
//                       ),
//                     ),
//                   ],
//                 ),
//               ],
//             ),
//           const SizedBox(height: 20),
//           Row(
//             mainAxisAlignment: MainAxisAlignment.spaceBetween,
//             children: [
//               Row(
//                 children: [
//                   _buildCurrencyInfo(
//                     "USD",
//                     "\$ ${_formatBalance(currentBalance)}",
//                   ),
//                   const SizedBox(width: 24),
//                   _buildCurrencyInfo(
//                     "BTC",
//                     "${_formatBalance(currentBalance * 0.000015)} BTC",
//                   ),
//                 ],
//               ),
//               Material(
//                 color: Colors.transparent,
//                 child: InkWell(
//                   onTap: () {
//                     // Reset to USD when adding funds
//                     _resetToUSD();
//                     Navigator.push(
//                       context,
//                       MaterialPageRoute(
//                         builder: (context) => LoadFundsScreen(),
//                       ),
//                     );
//                   },
//                   borderRadius: BorderRadius.circular(12),
//                   child: Container(
//                     padding: const EdgeInsets.symmetric(
//                       horizontal: 16,
//                       vertical: 8,
//                     ),
//                     decoration: BoxDecoration(
//                       color: Colors.white24,
//                       borderRadius: BorderRadius.circular(12),
//                     ),
//                     child: const Row(
//                       mainAxisSize: MainAxisSize.min,
//                       children: [
//                         Icon(Icons.add, color: Colors.white, size: 16),
//                         SizedBox(width: 4),
//                         Text(
//                           "Add",
//                           style: TextStyle(
//                             color: Colors.white,
//                             fontWeight: FontWeight.w600,
//                             fontSize: 13,
//                           ),
//                         ),
//                       ],
//                     ),
//                   ),
//                 ),
//               ),
//             ],
//           ),
//         ],
//       ),
//     );
//   }

//   Widget _buildCurrencyInfo(String title, String value) {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Text(
//           title,
//           style: const TextStyle(
//             color: Colors.white70,
//             fontSize: 11,
//             fontWeight: FontWeight.w500,
//           ),
//         ),
//         const SizedBox(height: 4),
//         Text(
//           value,
//           style: const TextStyle(
//             color: Colors.white,
//             fontSize: 14,
//             fontWeight: FontWeight.w600,
//           ),
//         ),
//       ],
//     );
//   }

//   // ============ ACTION BUTTONS ============

//   Widget _buildActionButtons() {
//     return Row(
//       mainAxisAlignment: MainAxisAlignment.spaceBetween,
//       children: [
//         _buildActionButton(
//           icon: Icons.arrow_upward,
//           title: "Send",
//           color: Theme.of(context).colorScheme.primary,
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => SendMoneyScreen()),
//             );
//           },
//         ),
//         _buildActionButton(
//           icon: Icons.arrow_downward,
//           title: "Request",
//           color: const Color(0xff00A86B),
//           onTap: () {
//             Navigator.push(
//               context,
//               MaterialPageRoute(builder: (context) => RequestsScreen()),
//             );
//           },
//         ),
//         _buildActionButton(
//           icon: Icons.currency_exchange,
//           title: "Exchange",
//           color: const Color(0xffFF6B35),
//           onTap: () {
//             showDialog(
//               context: context,
//               barrierDismissible: true,
//               builder: (BuildContext context) {
//                 return CurrencyExchangeDialog(
//                   title: "Currency Exchange",
//                   walletBalance: currentBalance,
//                   onBalanceUpdated: _updateBalance,
//                 );
//               },
//             );
//           },
//         ),
//         _buildActionButton(
//           icon: Icons.more_horiz,
//           title: "More",
//           color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
//           onTap: () {
//             // Show more options
//           },
//         ),
//       ],
//     );
//   }

//   Widget _buildActionButton({
//     required IconData icon,
//     required String title,
//     required Color color,
//     required VoidCallback onTap,
//   }) {
//     return InkWell(
//       onTap: onTap,
//       borderRadius: BorderRadius.circular(18),
//       child: Padding(
//         padding: const EdgeInsets.all(4.0),
//         child: Column(
//           mainAxisSize: MainAxisSize.min,
//           children: [
//             Container(
//               width: 56,
//               height: 56,
//               decoration: BoxDecoration(
//                 color: Colors.white,
//                 borderRadius: BorderRadius.circular(18),
//                 boxShadow: [
//                   BoxShadow(
//                     color: Colors.black.withOpacity(0.04),
//                     blurRadius: 8,
//                     offset: const Offset(0, 2),
//                   ),
//                 ],
//               ),
//               child: Icon(icon, color: color, size: 24),
//             ),
//             const SizedBox(height: 8),
//             Text(
//               title,
//               style: const TextStyle(
//                 color: Color(0xff4B5563),
//                 fontWeight: FontWeight.w500,
//                 fontSize: 12,
//               ),
//             ),
//           ],
//         ),
//       ),
//     );
//   }

//   // ============ CASHBACK CARD ============

//   Widget _buildCashbackCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: const Color(0xff172033),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Text(
//                 "🎉 Get 5% Cashback",
//                 style: TextStyle(
//                   color: Colors.white,
//                   fontWeight: FontWeight.bold,
//                   fontSize: 16,
//                 ),
//               ),
//               SizedBox(height: 4),
//               Text(
//                 "On all international transfers",
//                 style: TextStyle(color: Colors.white70, fontSize: 12),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//             decoration: BoxDecoration(
//               gradient: const LinearGradient(
//                 colors: [Color(0xffFF1744), Color(0xffD50000)],
//               ),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Text(
//               "Claim Now →",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ RECENT ACTIVITY ============

//   Widget _buildRecentActivitySection() {
//     return Column(
//       crossAxisAlignment: CrossAxisAlignment.start,
//       children: [
//         Row(
//           mainAxisAlignment: MainAxisAlignment.spaceBetween,
//           children: [
//             const Text(
//               "Recent Activity",
//               style: TextStyle(
//                 fontSize: 20,
//                 fontWeight: FontWeight.bold,
//                 color: Color(0xff1E293B),
//               ),
//             ),
//             TextButton(
//               onPressed: () {
//                 // Navigate to full transaction history
//               },
//               style: TextButton.styleFrom(
//                 foregroundColor: Theme.of(context).colorScheme.primary,
//               ),
//               child: const Text(
//                 "See All",
//                 style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
//               ),
//             ),
//           ],
//         ),
//         const SizedBox(height: 12),
//         Container(
//           decoration: BoxDecoration(
//             color: Colors.white,
//             borderRadius: BorderRadius.circular(20),
//             boxShadow: [
//               BoxShadow(
//                 color: Colors.black.withOpacity(0.03),
//                 blurRadius: 8,
//                 offset: const Offset(0, 2),
//               ),
//             ],
//           ),
//           child: isLoading && recentActivities.isEmpty
//               ? const Padding(
//                   padding: EdgeInsets.all(40),
//                   child: Center(child: CircularProgressIndicator()),
//                 )
//               : recentActivities.isEmpty
//                   ? const Padding(
//                       padding: EdgeInsets.all(40),
//                       child: Center(
//                         child: Column(
//                           children: [
//                             Icon(Icons.history, size: 48, color: Colors.grey),
//                             SizedBox(height: 12),
//                             Text(
//                               "No recent transactions",
//                               style: TextStyle(color: Colors.grey),
//                             ),
//                           ],
//                         ),
//                       ),
//                     )
//                   : Column(
//                       children: recentActivities.take(5).map((activity) {
//                         return ActivityTile(
//                           image: activity.image,
//                           title: activity.title,
//                           subtitle: activity.subtitle,
//                           amount: activity.isPositive
//                               ? "+\$${_formatBalance(activity.amount)}"
//                               : "-\$${_formatBalance(activity.amount.abs())}",
//                           isPositive: activity.isPositive,
//                         );
//                       }).toList(),
//                     ),
//         ),
//       ],
//     );
//   }

//   // ============ REFERRAL CARD ============

//   Widget _buildReferralCard() {
//     return Container(
//       width: double.infinity,
//       padding: const EdgeInsets.all(18),
//       decoration: BoxDecoration(
//         color: const Color(0xffFEF2F2),
//         border: Border.all(color: const Color(0xffFECACA), width: 1),
//         borderRadius: BorderRadius.circular(20),
//       ),
//       child: Row(
//         mainAxisAlignment: MainAxisAlignment.spaceBetween,
//         children: [
//           const Column(
//             crossAxisAlignment: CrossAxisAlignment.start,
//             children: [
//               Row(
//                 children: [
//                   Icon(Icons.people_alt, color: Color(0xffDC2626), size: 20),
//                   SizedBox(width: 8),
//                   Text(
//                     "Invite Friends!",
//                     style: TextStyle(
//                       color: Color(0xffDC2626),
//                       fontWeight: FontWeight.bold,
//                       fontSize: 16,
//                     ),
//                   ),
//                 ],
//               ),
//               SizedBox(height: 4),
//               Text(
//                 "Get \$10 for every referral",
//                 style: TextStyle(color: Color(0xff7F8C8D), fontSize: 12),
//               ),
//             ],
//           ),
//           Container(
//             padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
//             decoration: BoxDecoration(
//               color: const Color(0xffDC2626),
//               borderRadius: BorderRadius.circular(12),
//             ),
//             child: const Text(
//               "Invite Now",
//               style: TextStyle(
//                 color: Colors.white,
//                 fontWeight: FontWeight.w600,
//                 fontSize: 13,
//               ),
//             ),
//           ),
//         ],
//       ),
//     );
//   }

//   // ============ CURRENCY SELECTOR ============

//   void _showCurrencySelectorDialog(BuildContext context) {
//     showDialog(
//       context: context,
//       barrierDismissible: true,
//       builder: (BuildContext context) {
//         return CurrencyExchangeDialog(
//           title: "Select Currency",
//           walletBalance: currentBalance,
//           onBalanceUpdated: (amount, currency, symbol) {
//             // Update both the display balance AND the selected currency
//             _updateBalance(amount, currency, symbol);
//             _updateSelectedCurrency(currency, symbol);
//           },
//         );
//       },
//     );
//   }

//   // ============ CURRENCY LIST ============

//   final List<Currency> currencies = [
//     Currency(
//       code: "USD",
//       name: "US Dollar",
//       symbol: "\$",
//       rate: 1.00,
//       flag: "🇺🇸",
//     ),
//     Currency(code: "EUR", name: "Euro", symbol: "€", rate: 0.92, flag: "🇪🇺"),
//     Currency(
//       code: "GBP",
//       name: "British Pound",
//       symbol: "£",
//       rate: 0.79,
//       flag: "🇬🇧",
//     ),
//     Currency(
//       code: "JPY",
//       name: "Japanese Yen",
//       symbol: "¥",
//       rate: 149.50,
//       flag: "🇯🇵",
//     ),
//     Currency(
//       code: "INR",
//       name: "Indian Rupee",
//       symbol: "₹",
//       rate: 83.25,
//       flag: "🇮🇳",
//     ),
//     Currency(
//       code: "CAD",
//       name: "Canadian Dollar",
//       symbol: "C\$",
//       rate: 1.36,
//       flag: "🇨🇦",
//     ),
//     Currency(
//       code: "AUD",
//       name: "Australian Dollar",
//       symbol: "A\$",
//       rate: 1.52,
//       flag: "🇦🇺",
//     ),
//     Currency(
//       code: "CHF",
//       name: "Swiss Franc",
//       symbol: "CHF",
//       rate: 0.89,
//       flag: "🇨🇭",
//     ),
//     Currency(
//       code: "CNY",
//       name: "Chinese Yuan",
//       symbol: "¥",
//       rate: 7.19,
//       flag: "🇨🇳",
//     ),
//     Currency(
//       code: "KRW",
//       name: "South Korean Won",
//       symbol: "₩",
//       rate: 1335.00,
//       flag: "🇰🇷",
//     ),
//     Currency(
//       code: "SGD",
//       name: "Singapore Dollar",
//       symbol: "S\$",
//       rate: 1.34,
//       flag: "🇸🇬",
//     ),
//     Currency(
//       code: "MYR",
//       name: "Malaysian Ringgit",
//       symbol: "RM",
//       rate: 4.72,
//       flag: "🇲🇾",
//     ),
//     Currency(
//       code: "IDR",
//       name: "Indonesian Rupiah",
//       symbol: "Rp",
//       rate: 15650.00,
//       flag: "🇮🇩",
//     ),
//     Currency(
//       code: "PHP",
//       name: "Philippine Peso",
//       symbol: "₱",
//       rate: 56.20,
//       flag: "🇵🇭",
//     ),
//     Currency(
//       code: "VND",
//       name: "Vietnamese Dong",
//       symbol: "₫",
//       rate: 24600.00,
//       flag: "🇻🇳",
//     ),
//     Currency(
//       code: "THB",
//       name: "Thai Baht",
//       symbol: "฿",
//       rate: 35.80,
//       flag: "🇹🇭",
//     ),
//     Currency(
//       code: "AED",
//       name: "UAE Dirham",
//       symbol: "د.إ",
//       rate: 3.67,
//       flag: "🇦🇪",
//     ),
//     Currency(
//       code: "SAR",
//       name: "Saudi Riyal",
//       symbol: "﷼",
//       rate: 3.75,
//       flag: "🇸🇦",
//     ),
//     Currency(
//       code: "TRY",
//       name: "Turkish Lira",
//       symbol: "₺",
//       rate: 30.20,
//       flag: "🇹🇷",
//     ),
//     Currency(
//       code: "RUB",
//       name: "Russian Ruble",
//       symbol: "₽",
//       rate: 91.50,
//       flag: "🇷🇺",
//     ),
//     Currency(
//       code: "BRL",
//       name: "Brazilian Real",
//       symbol: "R\$",
//       rate: 5.05,
//       flag: "🇧🇷",
//     ),
//     Currency(
//       code: "MXN",
//       name: "Mexican Peso",
//       symbol: "\$",
//       rate: 17.15,
//       flag: "🇲🇽",
//     ),
//     Currency(
//       code: "ZAR",
//       name: "South African Rand",
//       symbol: "R",
//       rate: 18.80,
//       flag: "🇿🇦",
//     ),
//     Currency(
//       code: "NGN",
//       name: "Nigerian Naira",
//       symbol: "₦",
//       rate: 1510.00,
//       flag: "🇳🇬",
//     ),
//     Currency(
//       code: "PKR",
//       name: "Pakistani Rupee",
//       symbol: "₨",
//       rate: 279.50,
//       flag: "🇵🇰",
//     ),
//     Currency(
//       code: "BDT",
//       name: "Bangladeshi Taka",
//       symbol: "৳",
//       rate: 109.80,
//       flag: "🇧🇩",
//     ),
//     Currency(
//       code: "LKR",
//       name: "Sri Lankan Rupee",
//       symbol: "Rs",
//       rate: 322.00,
//       flag: "🇱🇰",
//     ),
//     Currency(
//       code: "NPR",
//       name: "Nepalese Rupee",
//       symbol: "Rs",
//       rate: 133.20,
//       flag: "🇳🇵",
//     ),
//   ];
// }

// // ============ ACTIVITY TILE WIDGET ============

// class ActivityTile extends StatelessWidget {
//   final String image;
//   final String title;
//   final String subtitle;
//   final String amount;
//   final bool isPositive;

//   const ActivityTile({
//     super.key,
//     required this.image,
//     required this.title,
//     required this.subtitle,
//     required this.amount,
//     required this.isPositive,
//   });

//   @override
//   Widget build(BuildContext context) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
//       child: Row(
//         children: [
//           CircleAvatar(
//             radius: 22,
//             backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
//             backgroundImage: NetworkImage(image),
//             onBackgroundImageError: (_, __) {},
//             child: image.isEmpty
//                 ? Icon(Icons.person, size: 22, color: Colors.grey)
//                 : null,
//           ),
//           const SizedBox(width: 12),
//           Expanded(
//             child: Column(
//               crossAxisAlignment: CrossAxisAlignment.start,
//               children: [
//                 Text(
//                   title,
//                   style: const TextStyle(
//                     fontWeight: FontWeight.w600,
//                     fontSize: 15,
//                     color: Color(0xff1E293B),
//                   ),
//                 ),
//                 const SizedBox(height: 4),
//                 Text(
//                   subtitle,
//                   style: const TextStyle(
//                     color: Color(0xff94A3B8),
//                     fontSize: 12,
//                   ),
//                 ),
//               ],
//             ),
//           ),
//           Text(
//             amount,
//             style: TextStyle(
//               fontWeight: FontWeight.w700,
//               fontSize: 16,
//               color: isPositive
//                   ? const Color(0xff10B981)
//                   : const Color(0xff1E293B),
//             ),
//           ),
//         ],
//       ),
//     );
//   }
// }

// // Activity model for recent transactions
// class Activity {
//   final String image;
//   final String title;
//   final String subtitle;
//   final double amount;
//   final bool isPositive;

//   Activity({
//     required this.image,
//     required this.title,
//     required this.subtitle,
//     required this.amount,
//     required this.isPositive,
//   });
// }

// // Currency model
// class Currency {
//   final String code;
//   final String name;
//   final String symbol;
//   final double rate;
//   final String flag;

//   Currency({
//     required this.code,
//     required this.name,
//     required this.symbol,
//     required this.rate,
//     required this.flag,
//   });
// }



// lib/view/navigation_screens/wallet_home_screen.dart
import 'package:apay/model/auth.dart';
import 'package:apay/model/profile_model.dart';
import 'package:apay/provider/balance_provider.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:apay/view/currency/currency_exchange_dialog.dart';
import 'package:apay/view/login_screen.dart';
import 'package:apay/view/payment/load_fund.dart';
import 'package:apay/view/payment/payment_request.dart';
import 'package:apay/view/payment/qrScanner.dart';
import 'package:apay/view/payment/send_money.dart';
import 'package:flutter/material.dart';
import 'package:dio/dio.dart';
import 'package:connectivity_plus/connectivity_plus.dart';
import 'dart:async';

class WalletHomeScreen extends StatefulWidget {
  WalletHomeScreen({super.key});

  @override
  State<WalletHomeScreen> createState() => _WalletHomeScreenState();
}

class _WalletHomeScreenState extends State<WalletHomeScreen>
    with AutomaticKeepAliveClientMixin, WidgetsBindingObserver {
  @override
  bool get wantKeepAlive => true;

  // ============ SERVICES ============
  final PreferencesService _prefs = PreferencesService();

  // ============ STATE VARIABLES ============
  String selectedCurrency = "USD";
  String selectedCurrencySymbol = "\$";
  double currentBalance = 0.0;
  bool isLoading = true;
  bool isRefreshing = false;
  String userImage = "";
  String userName = "";
  int notificationCount = 0;
  List<Activity> recentActivities = [];
  int buyRate = 0;
  int sellRate = 0;

  // Display variables for converted balance
  String _displayCurrency = "USD";
  String _displayCurrencySymbol = "\$";
  double _displayBalance = 0.0;

  ProfileModel? _profileData;

  // Server currencies
  List<CurrencyRate> _serverCurrencies = [];
  bool _isLoadingCurrencies = true;

  // Connectivity
  final Connectivity _connectivity = Connectivity();
  late StreamSubscription<List<ConnectivityResult>> _connectivitySubscription;
  bool _isConnected = true;

  // Debounce for refresh
  Timer? _refreshDebounce;

  // User tracking
  String? _currentUserId;
  String? _lastUserId;

  // Balance listener
  VoidCallback? _balanceListener;

  // ============ CURRENCY MANAGEMENT ============

  // Constants for SharedPreferences keys
  static const String _prefSelectedCurrency = 'selected_currency';
  static const String _prefSelectedCurrencySymbol = 'selected_currency_symbol';
  static const String _prefDisplayCurrency = 'display_currency';
  static const String _prefDisplayCurrencySymbol = 'display_currency_symbol';
  static const String _prefDisplayBalance = 'display_balance';

  // Load currency preferences
  Future<void> _loadCurrencyPreferences() async {
    try {
      final savedCurrency = await _prefs.getString(_prefSelectedCurrency);
      final savedSymbol = await _prefs.getString(_prefSelectedCurrencySymbol);
      final savedDisplayCurrency = await _prefs.getString(_prefDisplayCurrency);
      final savedDisplaySymbol = await _prefs.getString(
        _prefDisplayCurrencySymbol,
      );
      final savedDisplayBalance = await _prefs.getDouble(_prefDisplayBalance);

      setState(() {
        if (savedCurrency != null) {
          selectedCurrency = savedCurrency;
        }
        if (savedSymbol != null) {
          selectedCurrencySymbol = savedSymbol;
        }
        if (savedDisplayCurrency != null) {
          _displayCurrency = savedDisplayCurrency;
        }
        if (savedDisplaySymbol != null) {
          _displayCurrencySymbol = savedDisplaySymbol;
        }
        if (savedDisplayBalance != null) {
          _displayBalance = savedDisplayBalance;
        }
      });

      print('✅ Loaded currency preferences: $selectedCurrency');
    } catch (e) {
      print('❌ Error loading currency preferences: $e');
    }
  }

  // Save currency preferences
  Future<void> _saveCurrencyPreferences() async {
    try {
      await _prefs.setString(_prefSelectedCurrency, selectedCurrency);
      await _prefs.setString(
        _prefSelectedCurrencySymbol,
        selectedCurrencySymbol,
      );
      await _prefs.setString(_prefDisplayCurrency, _displayCurrency);
      await _prefs.setString(
        _prefDisplayCurrencySymbol,
        _displayCurrencySymbol,
      );
      await _prefs.setDouble(_prefDisplayBalance, _displayBalance);

      print('✅ Saved currency preferences: $selectedCurrency');
    } catch (e) {
      print('❌ Error saving currency preferences: $e');
    }
  }

  // Clear currency preferences (when user logs out)
  Future<void> _clearCurrencyPreferences() async {
    try {
      await _prefs.remove(_prefSelectedCurrency);
      await _prefs.remove(_prefSelectedCurrencySymbol);
      await _prefs.remove(_prefDisplayCurrency);
      await _prefs.remove(_prefDisplayCurrencySymbol);
      await _prefs.remove(_prefDisplayBalance);

      // Reset to USD
      _resetToUSD();

      print('✅ Cleared currency preferences');
    } catch (e) {
      print('❌ Error clearing currency preferences: $e');
    }
  }

void _resetToUSD() {
  print('🔄 Resetting to USD');
  setState(() {
    _displayBalance = currentBalance; // Reset to original USD balance
    _displayCurrency = "USD";
    _displayCurrencySymbol = "\$";
    selectedCurrency = "USD";
    selectedCurrencySymbol = "\$";
  });
  BalanceProvider().setBalance(currentBalance);
  BalanceProvider().setCurrency("USD", "\$");
  _saveCurrencyPreferences();
}

  // Update selected currency
  void _updateSelectedCurrency(String currencyCode, String symbol) {
    setState(() {
      selectedCurrency = currencyCode;
      selectedCurrencySymbol = symbol;
    });
    BalanceProvider().setCurrency(currencyCode, symbol);
    _saveCurrencyPreferences();
  }

  // Update display balance and currency
void _updateBalance(double amount, String currency, String symbol) {
  print('🔄 Updating balance: amount=$amount, currency=$currency, symbol=$symbol');
  print('   Current balance before update: $currentBalance');
  print('   Current display balance: $_displayBalance');
  
  setState(() {
    // Store the original USD balance separately
    // The amount passed from CurrencyExchangeDialog is already converted
    _displayBalance = amount;
    _displayCurrency = currency;
    _displayCurrencySymbol = symbol;
    
    // DO NOT update currentBalance with the converted amount!
    // currentBalance should always remain in USD
    // currentBalance stays the same
  });
  
  // Update BalanceProvider with the display values
  BalanceProvider().setBalance(amount);
  BalanceProvider().setCurrency(currency, symbol);
  _saveCurrencyPreferences();
  
  print('   After update: displayBalance=$_displayBalance, displayCurrency=$_displayCurrency');
  print('   Original USD balance remains: $currentBalance');
}

  // ============ LOAD SERVER CURRENCIES ============

  Future<void> _loadServerCurrencies() async {
    print('🌐 Loading server currencies...');
    try {
      final loginResponse = await _prefs.getLoginResponse();
      if (loginResponse != null && loginResponse.currencyRates.rates.isNotEmpty) {
        _serverCurrencies = loginResponse.currencyRates.rates;
        
        // Set default currency from user profile
        final defaultCurrency = loginResponse.user.defaultCurrency;
        if (defaultCurrency.isNotEmpty) {
          final rate = _serverCurrencies.firstWhere(
            (c) => c.currencyCode == defaultCurrency,
            orElse: () => _serverCurrencies.first,
          );
          selectedCurrency = rate.currencyCode;
          selectedCurrencySymbol = rate.symbol;
          _displayCurrency = rate.currencyCode;
          _displayCurrencySymbol = rate.symbol;
        }
        
        print('✅ Loaded ${_serverCurrencies.length} currencies from server');
        print('📍 Default currency: $selectedCurrency');
      } else {
        print('⚠️ No currencies found in server response, using fallback');
        _loadFallbackCurrencies();
      }
    } catch (e) {
      print('❌ Error loading server currencies: $e');
      _loadFallbackCurrencies();
    } finally {
      setState(() {
        _isLoadingCurrencies = false;
      });
    }
  }

  void _loadFallbackCurrencies() {
    // Fallback to USD only if server currencies fail
    _serverCurrencies = [
      CurrencyRate(
        countryName: 'United States',
        currencyCode: 'USD',
        currencyName: 'US Dollar',
        symbol: '\$',
        rate: 1.0,
      ),
    ];
    selectedCurrency = "USD";
    selectedCurrencySymbol = "\$";
    _displayCurrency = "USD";
    _displayCurrencySymbol = "\$";
  }

  // Get currency flag from server currency list
  String _getCurrencyFlag(String currencyCode) {
    final flagMap = {
      'USD': '🇺🇸',
      'EUR': '🇪🇺',
      'GBP': '🇬🇧',
      'JPY': '🇯🇵',
      'INR': '🇮🇳',
      'NPR': '🇳🇵',
      'CAD': '🇨🇦',
      'AUD': '🇦🇺',
      'CHF': '🇨🇭',
      'CNY': '🇨🇳',
      'KRW': '🇰🇷',
      'SGD': '🇸🇬',
      'MYR': '🇲🇾',
      'IDR': '🇮🇩',
      'AED': '🇦🇪',
      'SAR': '🇸🇦',
      'BRL': '🇧🇷',
      'MXN': '🇲🇽',
      'ZAR': '🇿🇦',
      'PKR': '🇵🇰',
      'BDT': '🇧🇩',
      'THB': '🇹🇭',
    };
    return flagMap[currencyCode] ?? '🌍';
  }

  // ============ BALANCE CHANGE LISTENER ============
  
  void _onBalanceChanged() {
    final provider = BalanceProvider();
    final newBalance = provider.balance;
    final currency = provider.currencyCode;
    final symbol = provider.currencySymbol;

    print('📢 Balance changed in provider: $newBalance $currency');

    if (mounted) {
      setState(() {
        currentBalance = newBalance;
        _displayBalance = newBalance;
        _displayCurrency = currency.isNotEmpty ? currency : "USD";
        _displayCurrencySymbol = symbol.isNotEmpty ? symbol : "\$";
        selectedCurrency = currency.isNotEmpty ? currency : "USD";
        selectedCurrencySymbol = symbol.isNotEmpty ? symbol : "\$";
      });

      // Save updated preferences
      _saveCurrencyPreferences();
      
      // Refresh transactions to show new activity
      _fetchTransactions();
    }
  }

  // ============ INIT ============

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('🏠 WalletHomeScreen - INIT STATE');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    
    // Setup balance listener
    _balanceListener = _onBalanceChanged;
    BalanceProvider().addListener(_balanceListener!);
    
    _initConnectivity();
    _loadUserData();
  }

  @override
  void dispose() {
    // Remove listener
    if (_balanceListener != null) {
      BalanceProvider().removeListener(_balanceListener!);
    }
    _refreshDebounce?.cancel();
    _connectivitySubscription.cancel();
    WidgetsBinding.instance.removeObserver(this);
    super.dispose();
  }

  // ============ DATA LOADING ============

  Future<void> _loadUserData() async {
    try {
      // Check if user changed
      await _checkUserChange();

      setState(() {
        isLoading = true;
      });

      // Load server currencies first
      await _loadServerCurrencies();

      // Load saved currency preferences
      await _loadCurrencyPreferences();

      // Fetch fresh data from API
      await Future.wait([_fetchUserData(), _fetchTransactions()]);

      setState(() {
        isLoading = false;
      });

      print('✅ All data loaded successfully');
    } catch (e) {
      print('❌ Error loading user data: $e');
      setState(() {
        isLoading = false;
      });
    }
  }

  Future<void> _checkUserChange() async {
    final userId = await _prefs.getUserId();

    if (_lastUserId != null && _lastUserId != userId) {
      // User changed - clear old data
      print('🔄 User changed from $_lastUserId to $userId');
      setState(() {
        _profileData = null;
        currentBalance = 0.0;
        _displayBalance = 0.0;
        recentActivities = [];
        userImage = "";
        userName = "";
        _serverCurrencies = [];
      });

      // Reset shared balance provider for new user
      BalanceProvider().clear();

      // Clear currency preferences for new user
      await _clearCurrencyPreferences();
    }

    _lastUserId = userId;
    _currentUserId = userId;
  }

  // ============ API CALLS ============

  Future<String?> getToken() async {
    try {
      final token = await _prefs.getAuthToken();
      if (token != null) {
        print('✅ Token found');
      } else {
        print('❌ No token found');
      }
      return token;
    } catch (e) {
      print('❌ Error getting token: $e');
      return null;
    }
  }

  Future<void> _fetchUserData() async {
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('👤 FETCHING USER PROFILE');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final token = await getToken();
      if (token == null) {
        setState(() => isLoading = false);
        return;
      }

      final dio = Dio();
      final response = await dio.get(
        'https://api.amejpays.com/v1/profile',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final profile = ProfileModel.fromJson(response.data);
        print(
          '✅ Profile loaded - User: ${profile.author.fullName}, Balance: ${profile.coins}',
        );

        setState(() {
          currentBalance = profile.coins;
          // Only update display balance if it's not already set
          if (_displayBalance == 0.0) {
            _displayBalance = profile.coins;
          }
          userImage = profile.author.image;
          userName = profile.author.getDisplayName();
          notificationCount = profile.author.notificationCount;
          buyRate = profile.rate.buy;
          sellRate = profile.rate.sell;
          isLoading = false;
          isRefreshing = false;
        });

        // Push the latest balance into BalanceProvider
        BalanceProvider().setProfile(profile);
        BalanceProvider().setCurrency(selectedCurrency, selectedCurrencySymbol);

        // Save currency preferences after profile load
        await _saveCurrencyPreferences();
      } else {
        print('❌ Profile fetch failed: ${response.statusCode}');
        setState(() {
          isLoading = false;
          isRefreshing = false;
        });
      }
    } catch (e) {
      print('❌ Error fetching user data: $e');
      setState(() {
        isLoading = false;
        isRefreshing = false;
      });

      if (mounted) {
        Navigator.pushAndRemoveUntil(
          context,
          MaterialPageRoute(
            builder: (_) => LoginScreen(),
          ),
          (route) => false,
        );
      }
    }
  }

  Future<void> _fetchTransactions() async {
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');
    print('📜 FETCHING TRANSACTIONS');
    print('━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━━');

    try {
      final token = await getToken();
      if (token == null) return;

      final dio = Dio();
      final response = await dio.get(
        'https://api.amejpays.com/v1/transactions',
        options: Options(
          headers: {'Authorization': 'Bearer $token'},
          sendTimeout: const Duration(seconds: 10),
          receiveTimeout: const Duration(seconds: 10),
        ),
      );

      print('📡 Response status: ${response.statusCode}');

      if (response.statusCode == 200) {
        final List<dynamic> transactions = response.data;
        print('✅ ${transactions.length} transactions received');

        final List<Activity> activities = [];

        for (var tx in transactions) {
          final amount = (tx['amount'] ?? 0).toDouble();
          final direction = tx['direction'] ?? '';
          final isPositive = direction == 'received' || direction == 'credit';
          final dateStr = tx['date'] ?? '';
          DateTime date = DateTime.parse(dateStr);
          String formattedDate = _formatDate(date);

          activities.add(
            Activity(
              image: tx['author']?['image'] ?? 'https://i.pravatar.cc/150',
              title: tx['title'] ?? 'Transaction',
              subtitle: formattedDate,
              amount: isPositive ? amount : -amount,
              isPositive: isPositive,
            ),
          );
        }

        setState(() {
          recentActivities = activities;
        });

        print('✅ ${activities.length} transactions displayed');
      } else {
        print('❌ Transactions fetch failed: ${response.statusCode}');
      }
    } catch (e) {
      print('❌ Error fetching transactions: $e');
    }
  }

  // ============ REFRESH ============

  Future<void> _refreshData() async {
    if (_refreshDebounce?.isActive ?? false) return;

    _refreshDebounce = Timer(Duration(milliseconds: 500), () async {
      setState(() {
        isRefreshing = true;
      });

      try {
        await Future.wait([
          _loadServerCurrencies(),
          _fetchUserData(),
          _fetchTransactions()
        ]);

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Data refreshed successfully'),
              backgroundColor: Colors.green,
              duration: Duration(seconds: 1),
            ),
          );
        }
      } catch (e) {
        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text('Refresh failed: ${e.toString()}'),
              backgroundColor: Colors.red,
            ),
          );
        }
      } finally {
        if (mounted) {
          setState(() {
            isRefreshing = false;
          });
        }
      }
    });
  }

  // ============ UI HELPERS ============

  String _formatDate(DateTime date) {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final yesterday = today.subtract(Duration(days: 1));
    final txDate = DateTime(date.year, date.month, date.day);

    if (txDate == today) {
      return 'Today, ${_formatTime(date)}';
    } else if (txDate == yesterday) {
      return 'Yesterday, ${_formatTime(date)}';
    } else {
      return '${date.month}/${date.day}, ${_formatTime(date)}';
    }
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatBalance(double balance) {
    return balance.toStringAsFixed(balance.truncate() == balance ? 0 : 2);
  }

  // ============ CONNECTIVITY ============

  Future<void> _initConnectivity() async {
    print('🌐 INITIALIZING CONNECTIVITY...');
    try {
      final result = await _connectivity.checkConnectivity();
      _isConnected = result != ConnectivityResult.none;
      print('📡 Initial connectivity: ${_isConnected ? "ONLINE" : "OFFLINE"}');

      _connectivitySubscription = _connectivity.onConnectivityChanged.listen(
        (results) {
          final wasConnected = _isConnected;
          _isConnected = results != ConnectivityResult.none;
          print(
            '📡 Connectivity changed: ${wasConnected ? "ONLINE" : "OFFLINE"} → ${_isConnected ? "ONLINE" : "OFFLINE"}',
          );

          if (!wasConnected && _isConnected) {
            print('🔄 Connection restored! Refreshing data...');
            _refreshData();
          }
        },
      );
    } catch (e) {
      print('❌ Error initializing connectivity: $e');
    }
  }

  // ============ UI BUILD ============

  @override
  Widget build(BuildContext context) {
    super.build(context);

    return Scaffold(
      backgroundColor: Color(0xffF4F5F7),
      body: RefreshIndicator(
        onRefresh: _refreshData,
        color: Theme.of(context).colorScheme.primary,
        child: CustomScrollView(
          physics: AlwaysScrollableScrollPhysics(),
          slivers: [
            // Custom AppBar
            SliverAppBar(
              pinned: true,
              floating: false,
              elevation: 0,
              leading: Container(
                margin: const EdgeInsets.only(left: 8),
                child: CircleAvatar(
                  radius: 18,
                  backgroundImage: userImage.isNotEmpty
                      ? NetworkImage(userImage)
                      : null,
                  child: userImage.isEmpty
                      ? Icon(Icons.person, size: 20, color: Colors.grey)
                      : null,
                ),
              ),
              title: Row(
                children: [
                  Image.asset(
                    'assets/images/logo.png',
                    height: 28,
                    fit: BoxFit.contain,
                    errorBuilder: (context, error, stackTrace) => Text(
                      "äPay",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                  if (!_isConnected)
                    Container(
                      margin: const EdgeInsets.only(left: 8),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 6,
                        vertical: 2,
                      ),
                      decoration: BoxDecoration(
                        color: Colors.red.withOpacity(0.1),
                        borderRadius: BorderRadius.circular(4),
                      ),
                      child: const Text(
                        "Offline",
                        style: TextStyle(fontSize: 10, color: Colors.red),
                      ),
                    ),
                ],
              ),
              centerTitle: false,
              actions: [
                // Currency Selector
                GestureDetector(
                  onTap: _isLoadingCurrencies ? null : () => _showCurrencySelectorDialog(context),
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 6,
                    ),
                    decoration: BoxDecoration(
                      color: Theme.of(context).colorScheme.surfaceVariant,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          _getCurrencyFlag(selectedCurrency),
                          style: TextStyle(fontSize: 14),
                        ),
                        SizedBox(width: 4),
                        Text(
                          selectedCurrency,
                          style: TextStyle(
                            fontWeight: FontWeight.w600,
                            fontSize: 13,
                            color: Theme.of(context).colorScheme.primary,
                          ),
                        ),
                        Icon(
                          Icons.arrow_drop_down,
                          size: 18,
                          color: Theme.of(context).colorScheme.primary,
                        ),
                      ],
                    ),
                  ),
                ),
                const SizedBox(width: 8),
                // QR Code Button
                IconButton(
                  onPressed: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => QRScannerScreen(),
                      ),
                    );
                  },
                  icon: Icon(
                    Icons.qr_code_2,
                    color: Theme.of(context).colorScheme.primary,
                    size: 22,
                  ),
                ),
                // Notification Button
                Stack(
                  children: [
                    IconButton(
                      onPressed: () {
                        // Navigate to notifications screen
                      },
                      icon: Icon(
                        Icons.notifications_none,
                        color: Theme.of(context).colorScheme.primary,
                        size: 24,
                      ),
                    ),
                    if (notificationCount > 0)
                      Positioned(
                        right: 4,
                        top: 4,
                        child: Container(
                          width: 8,
                          height: 8,
                          decoration: const BoxDecoration(
                            color: Colors.red,
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                  ],
                ),
                const SizedBox(width: 4),
              ],
            ),
            // Body content
            SliverPadding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              sliver: SliverList(
                delegate: SliverChildListDelegate([
                  const SizedBox(height: 20),
                  // Balance Card
                  _buildBalanceCard(),
                  const SizedBox(height: 24),
                  // Action Buttons
                  _buildActionButtons(),
                  const SizedBox(height: 24),
                  // Cashback Card
                  _buildCashbackCard(),
                  const SizedBox(height: 28),
                  // Recent Activity Section
                  _buildRecentActivitySection(),
                  const SizedBox(height: 28),
                  // Referral Card
                  _buildReferralCard(),
                  const SizedBox(height: 80),
                ]),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ BALANCE CARD ============

 // lib/view/navigation_screens/wallet_home_screen.dart
// Update the _buildBalanceCard method

// lib/view/navigation_screens/wallet_home_screen.dart
// Complete _buildBalanceCard method with proper flag handling

Widget _buildBalanceCard() {
  // Determine if we're showing a converted balance
  // Check if display currency is not USD AND display balance is different from current balance
  bool isConverted = _displayCurrency != "USD" && _displayBalance != currentBalance;
  
  String displayBalance;
  String displaySymbol;
  String displayFlag;
  
  if (isConverted) {
    // Show converted balance with the selected currency
    displayBalance = _formatBalance(_displayBalance);
    displaySymbol = _displayCurrencySymbol;
    displayFlag = _getCurrencyFlag(_displayCurrency);
    print('🟢 Showing converted balance: $displaySymbol $displayBalance ($_displayCurrency)');
  } else {
    // Show USD balance
    displayBalance = _formatBalance(currentBalance);
    displaySymbol = "\$";
    displayFlag = "🇺🇸";
    print('🟢 Showing USD balance: \$ $displayBalance');
  }

  return Container(
    width: double.infinity,
    padding: const EdgeInsets.all(20),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(24),
      gradient: const LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [Color(0xff143C8F), Color(0xff246BFD)],
      ),
      boxShadow: [
        BoxShadow(
          color: Colors.blue.withOpacity(0.2),
          blurRadius: 12,
          offset: const Offset(0, 6),
        ),
      ],
    ),
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Icon(
              Icons.account_balance_wallet_outlined,
              color: Colors.white70,
              size: 20,
            ),
            const SizedBox(width: 8),
            Text(
              isConverted ? "Converted Balance" : "Total Balance",
              style: const TextStyle(
                color: Colors.white70,
                fontSize: 14,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (isConverted)
              Container(
                margin: const EdgeInsets.only(left: 8),
                padding: const EdgeInsets.symmetric(
                  horizontal: 6,
                  vertical: 2,
                ),
                decoration: BoxDecoration(
                  color: Colors.green.withOpacity(0.3),
                  borderRadius: BorderRadius.circular(4),
                ),
                child: const Text(
                  "CONVERTED",
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: 12),
        if (isLoading && currentBalance == 0)
          const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2,
              color: Colors.white,
            ),
          )
        else
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Text(displayFlag, style: const TextStyle(fontSize: 28)),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      "$displaySymbol $displayBalance",
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 36,
                        fontWeight: FontWeight.bold,
                        letterSpacing: 1,
                      ),
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                ],
              ),
            ],
          ),
        const SizedBox(height: 20),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                _buildCurrencyInfo(
                  "USD",
                  "\$ ${_formatBalance(currentBalance)}",
                ),
                const SizedBox(width: 24),
                _buildCurrencyInfo(
                  "BTC",
                  "${_formatBalance(currentBalance * 0.000015)} BTC",
                ),
              ],
            ),
            Material(
              color: Colors.transparent,
              child: InkWell(
                onTap: () {
                  // Reset to USD when adding funds
                  _resetToUSD();
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => LoadFundsScreen(),
                    ),
                  );
                },
                borderRadius: BorderRadius.circular(12),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.white24,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: const Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add, color: Colors.white, size: 16),
                      SizedBox(width: 4),
                      Text(
                        "Add",
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.w600,
                          fontSize: 13,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    ),
  );
}

  Widget _buildCurrencyInfo(String title, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: Colors.white70,
            fontSize: 11,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(
            color: Colors.white,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  // ============ ACTION BUTTONS ============

  Widget _buildActionButtons() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        _buildActionButton(
          icon: Icons.arrow_upward,
          title: "Send",
          color: Theme.of(context).colorScheme.primary,
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => SendMoneyScreen()),
            );
          },
        ),
        _buildActionButton(
          icon: Icons.arrow_downward,
          title: "Request",
          color: const Color(0xff00A86B),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => RequestsScreen()),
            );
          },
        ),
        _buildActionButton(
          icon: Icons.currency_exchange,
          title: "Exchange",
          color: const Color(0xffFF6B35),
          onTap: _showCurrencyExchangeDialog,
        ),
        _buildActionButton(
          icon: Icons.more_horiz,
          title: "More",
          color: Theme.of(context).textTheme.bodySmall?.color ?? Colors.grey,
          onTap: () {
            // Show more options
          },
        ),
      ],
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required String title,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(18),
      child: Padding(
        padding: const EdgeInsets.all(4.0),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 56,
              height: 56,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(18),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withOpacity(0.04),
                    blurRadius: 8,
                    offset: const Offset(0, 2),
                  ),
                ],
              ),
              child: Icon(icon, color: color, size: 24),
            ),
            const SizedBox(height: 8),
            Text(
              title,
              style: const TextStyle(
                color: Color(0xff4B5563),
                fontWeight: FontWeight.w500,
                fontSize: 12,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // ============ CASHBACK CARD ============

  Widget _buildCashbackCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xff172033),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                "🎉 Get 5% Cashback",
                style: TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),
              SizedBox(height: 4),
              Text(
                "On all international transfers",
                style: TextStyle(color: Colors.white70, fontSize: 12),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              gradient: const LinearGradient(
                colors: [Color(0xffFF1744), Color(0xffD50000)],
              ),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "Claim Now →",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============ RECENT ACTIVITY ============

  Widget _buildRecentActivitySection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              "Recent Activity",
              style: TextStyle(
                fontSize: 20,
                fontWeight: FontWeight.bold,
                color: Color(0xff1E293B),
              ),
            ),
            TextButton(
              onPressed: () {
                // Navigate to full transaction history
              },
              style: TextButton.styleFrom(
                foregroundColor: Theme.of(context).colorScheme.primary,
              ),
              child: const Text(
                "See All",
                style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13),
              ),
            ),
          ],
        ),
        const SizedBox(height: 12),
        Container(
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.03),
                blurRadius: 8,
                offset: const Offset(0, 2),
              ),
            ],
          ),
          child: isLoading && recentActivities.isEmpty
              ? const Padding(
                  padding: EdgeInsets.all(40),
                  child: Center(child: CircularProgressIndicator()),
                )
              : recentActivities.isEmpty
                  ? const Padding(
                      padding: EdgeInsets.all(40),
                      child: Center(
                        child: Column(
                          children: [
                            Icon(Icons.history, size: 48, color: Colors.grey),
                            SizedBox(height: 12),
                            Text(
                              "No recent transactions",
                              style: TextStyle(color: Colors.grey),
                            ),
                          ],
                        ),
                      ),
                    )
                  : Column(
                      children: recentActivities.take(5).map((activity) {
                        return ActivityTile(
                          image: activity.image,
                          title: activity.title,
                          subtitle: activity.subtitle,
                          amount: activity.isPositive
                              ? "+\$${_formatBalance(activity.amount)}"
                              : "-\$${_formatBalance(activity.amount.abs())}",
                          isPositive: activity.isPositive,
                        );
                      }).toList(),
                    ),
        ),
      ],
    );
  }

  // ============ REFERRAL CARD ============

  Widget _buildReferralCard() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: const Color(0xffFEF2F2),
        border: Border.all(color: const Color(0xffFECACA), width: 1),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          const Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Icon(Icons.people_alt, color: Color(0xffDC2626), size: 20),
                  SizedBox(width: 8),
                  Text(
                    "Invite Friends!",
                    style: TextStyle(
                      color: Color(0xffDC2626),
                      fontWeight: FontWeight.bold,
                      fontSize: 16,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 4),
              Text(
                "Get \$10 for every referral",
                style: TextStyle(color: Color(0xff7F8C8D), fontSize: 12),
              ),
            ],
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
            decoration: BoxDecoration(
              color: const Color(0xffDC2626),
              borderRadius: BorderRadius.circular(12),
            ),
            child: const Text(
              "Invite Now",
              style: TextStyle(
                color: Colors.white,
                fontWeight: FontWeight.w600,
                fontSize: 13,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // ============ CURRENCY EXCHANGE DIALOG ============

  void _showCurrencyExchangeDialog() {
    print('🔄 Opening Currency Exchange Dialog');
    
    if (_serverCurrencies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No currencies available. Please refresh.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CurrencyExchangeDialog(
          title: "Currency Exchange",
          walletBalance: currentBalance,
          onBalanceUpdated: _updateBalance,
        );
      },
    );
  }

  // ============ CURRENCY SELECTOR ============

  void _showCurrencySelectorDialog(BuildContext context) {
    if (_serverCurrencies.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No currencies available. Please refresh.'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: true,
      builder: (BuildContext context) {
        return CurrencyExchangeDialog(
          title: "Select Currency",
          walletBalance: currentBalance,
          onBalanceUpdated: (amount, currency, symbol) {
            // Update both the display balance AND the selected currency
            _updateBalance(amount, currency, symbol);
            _updateSelectedCurrency(currency, symbol);
          },
        );
      },
    );
  }
}

// ============ ACTIVITY TILE WIDGET ============

class ActivityTile extends StatelessWidget {
  final String image;
  final String title;
  final String subtitle;
  final String amount;
  final bool isPositive;

  const ActivityTile({
    super.key,
    required this.image,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          CircleAvatar(
            radius: 22,
            backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
            backgroundImage: NetworkImage(image),
            onBackgroundImageError: (_, __) {},
            child: image.isEmpty
                ? Icon(Icons.person, size: 22, color: Colors.grey)
                : null,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontWeight: FontWeight.w600,
                    fontSize: 15,
                    color: Color(0xff1E293B),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: Color(0xff94A3B8),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          Text(
            amount,
            style: TextStyle(
              fontWeight: FontWeight.w700,
              fontSize: 16,
              color: isPositive
                  ? const Color(0xff10B981)
                  : const Color(0xff1E293B),
            ),
          ),
        ],
      ),
    );
  }
}

// Activity model for recent transactions
class Activity {
  final String image;
  final String title;
  final String subtitle;
  final double amount;
  final bool isPositive;

  Activity({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
  });
}