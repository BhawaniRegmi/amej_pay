// lib/view/load_funds_screen.dart
import 'package:apay/service/api_service.dart';
import 'package:apay/view/home_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_stripe/flutter_stripe.dart';
import 'package:intl/intl.dart';

class LoadFundsScreen extends StatefulWidget {
  LoadFundsScreen({super.key});

  @override
  State<LoadFundsScreen> createState() => _LoadFundsScreenState();
}

class _LoadFundsScreenState extends State<LoadFundsScreen> {
  final TextEditingController _amountController = TextEditingController();
  final _formKey = GlobalKey<FormState>();

  late ApiService _apiService;

  bool _isLoading = false;
  bool _isProcessingPayment = false;
  String? _errorMessage;

  Color get primaryBlue => Theme.of(context).colorScheme.primary;
  Color get darkBlue => Theme.of(context).colorScheme.primary;

  static const double minAmount = 0.50;
  final List<double> suggestedAmounts = [10, 20, 50, 100, 200];

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _initStripe();
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }

  // Initialize Stripe with publishable key from API or config
  Future<void> _initStripe() async {
    try {
      // Note: In production, you might want to fetch this from an endpoint
      // but for now, use the test key from documentation
      Stripe.publishableKey =
          "pk_test_51TNz5CGnZOI7atnJFB8EKfOoeLxKUmjfTeaNkrgXpr7GEwPe8QuGfgNeCN8RTEY3wY6uB9a0EYAgSCtbF9RjFFne00uyacsWoK";
      await Stripe.instance.applySettings();
      print('✅ Stripe initialized successfully');
    } catch (e) {
      print('❌ Error initializing Stripe: $e');
      if (mounted) {
        setState(() {
          _errorMessage = 'Failed to initialize payment system';
        });
      }
    }
  }

  // Load funds using Stripe - UPDATED to match API contract
  Future<void> _loadFunds() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final amount = double.parse(_amountController.text);

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      print('📤 Creating payment intent for amount: $amount');

      // Call the correct endpoint as per documentation
      final response = await _apiService.initiatePayment(
        gateway: 'stripe',
        amount: amount,
        purpose: 'wallet_load',
      );

      print('📥 Payment initiation response: $response');

      // Check if we have client_secret (card gateway)
      if (response['client_secret'] != null) {
        final clientSecret = response['client_secret'];
        final publishableKey = response['publishable_key'];

        // Update Stripe publishable key if provided
        if (publishableKey != null && publishableKey != Stripe.publishableKey) {
          Stripe.publishableKey = publishableKey;
          await Stripe.instance.applySettings();
        }

        await _initPaymentSheet(clientSecret, amount);
        await _presentPaymentSheet(amount);
      } else if (response['redirect_url'] != null) {
        // Handle redirect gateways if needed
        _errorMessage = 'Redirect payment method not implemented yet';
        setState(() {
          _isLoading = false;
        });
      } else {
        throw Exception('Invalid response from server - missing payment data');
      }
    } catch (e) {
      print('❌ Error loading funds: $e');
      setState(() {
        _isLoading = false;
        _errorMessage = _getUserFriendlyErrorMessage(e.toString());
      });
      _showSnackBar(_errorMessage!, isError: true);
    }
  }

  String _getUserFriendlyErrorMessage(String error) {
    if (error.contains('400'))
      return 'Invalid amount or payment method. Please try again.';
    if (error.contains('401') || error.contains('403'))
      return 'Session expired. Please login again.';
    if (error.contains('501'))
      return 'Payment method unavailable. Please try another method.';
    if (error.contains('502'))
      return 'Could not start payment. Please try again.';
    return error.replaceAll('Exception: ', '');
  }

  // Initialize payment sheet
  Future<void> _initPaymentSheet(String clientSecret, double amount) async {
    try {
      await Stripe.instance.initPaymentSheet(
        paymentSheetParameters: SetupPaymentSheetParameters(
          paymentIntentClientSecret: clientSecret,
          merchantDisplayName: 'AmejPay',
          style: ThemeMode.light,
          customFlow: false,
          applePay: null,
          googlePay: null,
        ),
      );
      print('✅ Payment sheet initialized');
    } catch (e) {
      print('❌ Error initializing payment sheet: $e');
      throw Exception('Failed to initialize payment. Please try again.');
    }
  }

  // Present payment sheet and confirm payment
  Future<void> _presentPaymentSheet(double amount) async {
    setState(() {
      _isProcessingPayment = true;
    });

    try {
      // This confirms the payment with Stripe
      await Stripe.instance.presentPaymentSheet();

      print('✅ Payment successful - card charged');
      print('⚠️ Wallet credit will arrive via webhook shortly');

      setState(() {
        _isProcessingPayment = false;
        _isLoading = false;
      });

      // Show success and wait for webhook
      await _showSuccessDialog(amount);
      await _waitForBalanceUpdate();

      if (mounted) {
        Navigator.pushReplacement(
          context,
          MaterialPageRoute(builder: (context) => const HomeScreen()),
        );
      }
    } catch (e) {
      print('❌ Payment error: $e');
      setState(() {
        _isProcessingPayment = false;
        _isLoading = false;
      });

      String errorMessage = e.toString();
      if (errorMessage.toLowerCase().contains('canceled')) {
        errorMessage = 'Payment was cancelled';
      }

      _showSnackBar(errorMessage, isError: true);
    }
  }

  // Wait for webhook to process and credit wallet
  Future<void> _waitForBalanceUpdate() async {
    if (mounted) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Payment received! Updating balance...'),
          backgroundColor: Colors.orange,
          duration: Duration(seconds: 3),
        ),
      );
    }

    // Poll for balance update (webhook typically processes within 2-5 seconds)
    int attempts = 0;
    const maxAttempts = 15;
    double? lastBalance;

    while (attempts < maxAttempts) {
      await Future.delayed(Duration(seconds: 1));
      attempts++;

      try {
        final profile = await _apiService.getProfile();
        final newBalance = profile['coins']?.toDouble();

        print('Polling balance attempt $attempts/$maxAttempts: $newBalance');

        // If balance changed from last check, we're done
        if (lastBalance != null && newBalance != lastBalance) {
          print('✅ Balance updated from $lastBalance to $newBalance');
          if (mounted) {
            ScaffoldMessenger.of(context).showSnackBar(
              const SnackBar(
                content: Text('Wallet updated successfully!'),
                backgroundColor: Colors.green,
                duration: Duration(seconds: 2),
              ),
            );
          }
          break;
        }

        lastBalance = newBalance;

        // If we found a balance greater than before, we're done
        if (attempts > 3 && newBalance != null && newBalance > 0) {
          // Check if this is actually an increase from previous known balance
          break;
        }
      } catch (e) {
        print('Error polling balance: $e');
      }
    }
  }

  // Show success dialog
  Future<void> _showSuccessDialog(double amount) async {
    final formatCurrency = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );

    return showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Column(
          children: [
            Icon(Icons.check_circle, color: Colors.green, size: 60),
            SizedBox(height: 16),
            Text(
              'Payment Successful!',
              style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '${formatCurrency.format(amount)} has been charged to your card.',
            ),
            const SizedBox(height: 8),
            Text(
              'Your wallet will be credited momentarily.',
              style: TextStyle(fontSize: 14, color: Colors.grey[600]),
            ),
            const SizedBox(height: 12),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.blue.shade50,
                borderRadius: BorderRadius.circular(8),
              ),
              child: const Row(
                children: [
                  Icon(Icons.info_outline, size: 16, color: Colors.blue),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      'Balance updates within seconds after payment confirmation',
                      style: TextStyle(fontSize: 12, color: Colors.blue),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        actions: [
          // ElevatedButton(
          //   onPressed: () => Navigator.pop(context),
          //   style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
          //   child: const Text('OK'),
          // ),
          ElevatedButton(
            onPressed: () {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => const HomeScreen()),
                (Route<dynamic> route) => false,
              );
            },
            style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
            child: const Text('OK', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    // Navigator.pushReplacement(
    //   context,
    //   MaterialPageRoute(builder: (context) => const HomeScreen()),
    // );
    // return false;


    Navigator.pop(context);
    return false;
  }

  String? validateAmount(String? value) {
    if (value == null || value.isEmpty) return 'Please enter an amount';
    final amount = double.tryParse(value);
    if (amount == null) return 'Please enter a valid number';
    if (amount < minAmount)
      return 'Minimum amount is \$${minAmount.toStringAsFixed(2)}';
    if (amount > 5000) return 'Maximum amount is \$5,000.00 per transaction';
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: SingleChildScrollView(
            child: Column(
              children: [
                Container(
                  color: Colors.white,
                  padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: Icon(
                          Icons.arrow_back,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                          size: 22,
                        ),
                        onPressed: _onWillPop,
                      ),
                      const Text(
                        "Load Funds",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      const SizedBox(width: 48),
                    ],
                  ),
                ),
                const Divider(height: 1),

                Padding(
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Info Card
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          gradient: LinearGradient(
                            colors: [primaryBlue, darkBlue],
                          ),
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: const Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.account_balance_wallet,
                                  color: Colors.white,
                                ),
                                SizedBox(width: 12),
                                Text(
                                  'Add Money to Wallet',
                                  style: TextStyle(
                                    fontSize: 18,
                                    fontWeight: FontWeight.bold,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                            SizedBox(height: 12),
                            Text(
                              'Secure payment processing by Stripe',
                              style: TextStyle(color: Colors.white70),
                            ),
                            SizedBox(height: 4),
                            Text(
                              'Your card is never stored on our servers',
                              style: TextStyle(
                                color: Colors.white54,
                                fontSize: 12,
                              ),
                            ),
                          ],
                        ),
                      ),

                      const SizedBox(height: 24),

                      // Amount Input Form
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(22),
                          child: Column(
                            children: [
                              Form(
                                key: _formKey,
                                child: Container(
                                  decoration: BoxDecoration(
                                    color: Theme.of(
                                      context,
                                    ).colorScheme.surface,
                                    borderRadius: BorderRadius.circular(16),
                                    border: Border.all(
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.outlineVariant,
                                    ),
                                  ),
                                  child: TextFormField(
                                    controller: _amountController,
                                    validator: validateAmount,
                                    keyboardType: TextInputType.number,
                                    style: const TextStyle(
                                      fontSize: 24,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    decoration: const InputDecoration(
                                      prefixText: '\$ ',
                                      hintText: '0.00',
                                      border: InputBorder.none,
                                      contentPadding: EdgeInsets.symmetric(
                                        horizontal: 16,
                                        vertical: 18,
                                      ),
                                    ),
                                  ),
                                ),
                              ),

                              const SizedBox(height: 20),
                              Wrap(
                                spacing: 12,
                                runSpacing: 12,
                                children: suggestedAmounts
                                    .map(
                                      (amount) =>
                                          _buildSuggestedAmountChip(amount),
                                    )
                                    .toList(),
                              ),

                              const SizedBox(height: 28),

                              SizedBox(
                                width: double.infinity,
                                height: 56,
                                child: ElevatedButton(
                                  onPressed:
                                      (_isLoading || _isProcessingPayment)
                                      ? null
                                      : _loadFunds,
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: primaryBlue,
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _isLoading || _isProcessingPayment
                                      ? const SizedBox(
                                          height: 24,
                                          width: 24,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            color: Colors.white,
                                          ),
                                        )
                                      : const Text(
                                          'Add Funds',
                                          style: TextStyle(
                                            fontSize: 18,
                                            fontWeight: FontWeight.w600,
                                            color: Colors.white,
                                          ),
                                        ),
                                ),
                              ),

                              if (_errorMessage != null) ...[
                                const SizedBox(height: 16),
                                Container(
                                  padding: const EdgeInsets.all(12),
                                  decoration: BoxDecoration(
                                    color: Colors.red.withOpacity(0.1),
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                  child: Row(
                                    children: [
                                      const Icon(
                                        Icons.error_outline,
                                        color: Colors.red,
                                        size: 20,
                                      ),
                                      const SizedBox(width: 12),
                                      Expanded(
                                        child: Text(
                                          _errorMessage!,
                                          style: const TextStyle(
                                            color: Colors.red,
                                            fontSize: 14,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ],

                              const SizedBox(height: 16),
                              // Security note
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: Colors.grey.shade50,
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: const Row(
                                  children: [
                                    Icon(
                                      Icons.security,
                                      size: 16,
                                      color: Colors.grey,
                                    ),
                                    SizedBox(width: 8),
                                    Expanded(
                                      child: Text(
                                        'PCI compliant • Secure payment processing',
                                        style: TextStyle(
                                          fontSize: 12,
                                          color: Colors.grey,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildSuggestedAmountChip(double amount) {
    final formatCurrency = NumberFormat.currency(
      symbol: '\$',
      decimalDigits: 2,
    );
    return FilterChip(
      label: Text(formatCurrency.format(amount)),
      selected: _amountController.text == amount.toString(),
      onSelected: (selected) {
        setState(() {
          _amountController.text = amount.toString();
          _errorMessage = null;
        });
      },
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      selectedColor: primaryBlue.withOpacity(0.1),
    );
  }
}
