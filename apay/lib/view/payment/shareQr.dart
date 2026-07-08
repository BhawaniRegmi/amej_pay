// share_qr_screen.dart
import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:qr_flutter/qr_flutter.dart';
import 'package:share_plus/share_plus.dart';
import 'package:screenshot/screenshot.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ShareQRScreen extends StatefulWidget {
  ShareQRScreen({super.key});

  @override
  State<ShareQRScreen> createState() => _ShareQRScreenState();
}

class _ShareQRScreenState extends State<ShareQRScreen> {
  final ScreenshotController _screenshotController = ScreenshotController();
  String _userQRData = '';
  String _userName = '';
  String _userID = '';
  double _selectedAmount = 0;
  bool _isCustomAmount = true;
  final TextEditingController _amountController = TextEditingController();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    setState(() {
      _userID =
          prefs.getString('user_id') ??
          'USER${DateTime.now().millisecondsSinceEpoch}';
      _userName = prefs.getString('user_name') ?? 'Alex Morgan';
      _generateQRData();
    });
  }

  void _generateQRData() {
    // Format: user_id|amount|user_name
    if (_isCustomAmount) {
      _userQRData = '$_userID|0|$_userName';
    } else {
      _userQRData = '$_userID|${_selectedAmount.toStringAsFixed(2)}|$_userName';
    }
    setState(() {});
  }

  void _updateAmount(double amount) {
    setState(() {
      _selectedAmount = amount;
      _isCustomAmount = false;
      _generateQRData();
    });
  }

  void _setCustomAmount() {
    setState(() {
      _isCustomAmount = true;
      _generateQRData();
    });
  }

  Future<void> _shareQR() async {
    try {
      final Uint8List? image = await _screenshotController.capture();
      if (image != null) {
        await Share.shareXFiles(
          [XFile.fromData(image, name: 'qr_code.png', mimeType: 'image/png')],
          text:
              'Scan this QR code to pay me on AmejPay\n\nMy User ID: $_userID',
        );
      } else {
        _showSnackBar('Failed to capture QR code', isError: true);
      }
    } catch (e) {
      _showSnackBar('Error sharing QR code', isError: true);
    }
  }

  Future<void> _saveQR() async {
    try {
      final Uint8List? image = await _screenshotController.capture();
      if (image != null) {
        // Request storage permission and save
        // For now, just share
        await Share.shareXFiles([
          XFile.fromData(image, name: 'qr_code.png', mimeType: 'image/png'),
        ], text: 'My AmejPay QR Code');
      }
    } catch (e) {
      _showSnackBar('Error saving QR code', isError: true);
    }
  }

  void _showSnackBar(String message, {bool isError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
        title: const Text('My QR Code'),

        foregroundColor: Colors.black,
        elevation: 0,
        actions: [
          IconButton(icon: const Icon(Icons.share), onPressed: _shareQR),
          IconButton(icon: const Icon(Icons.save_alt), onPressed: _saveQR),
        ],
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            SizedBox(height: 20),

            // QR Code Container
            Screenshot(
              controller: _screenshotController,
              child: Container(
                margin: EdgeInsets.all(20),
                padding: EdgeInsets.all(30),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(24),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withOpacity(0.1),
                      blurRadius: 20,
                      offset: const Offset(0, 5),
                    ),
                  ],
                ),
                child: Column(
                  children: [
                    // Profile Image
                    CircleAvatar(
                      radius: 40,
                      backgroundImage: NetworkImage(
                        'https://images.unsplash.com/photo-1500648767791-00dcc994a43e',
                      ),
                    ),
                    SizedBox(height: 12),

                    // User Name
                    Text(
                      _userName,
                      style: TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    SizedBox(height: 4),

                    // User ID
                    Container(
                      padding: EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: Color(0xffEEF4FF),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        'ID: $_userID',
                        style: TextStyle(
                          fontSize: 12,
                          color: Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    SizedBox(height: 24),

                    // QR Code
                    Container(
                      padding: const EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                        boxShadow: [
                          BoxShadow(
                            color: Colors.grey.withOpacity(0.2),
                            blurRadius: 10,
                            offset: const Offset(0, 2),
                          ),
                        ],
                      ),
                      child: QrImageView(
                        data: _userQRData,
                        version: QrVersions.auto,
                        size: 200,

                        errorCorrectionLevel: QrErrorCorrectLevel.H,
                      ),
                    ),

                    SizedBox(height: 24),

                    // Amount Section
                    Container(
                      padding: EdgeInsets.all(16),
                      decoration: BoxDecoration(
                        color: Theme.of(context).colorScheme.surface,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: Column(
                        children: [
                          Text(
                            'Request Amount',
                            style: TextStyle(
                              fontSize: 14,
                              color: Theme.of(
                                context,
                              ).textTheme.bodySmall?.color,
                            ),
                          ),
                          SizedBox(height: 8),
                          if (!_isCustomAmount)
                            Text(
                              '\$${_selectedAmount.toStringAsFixed(2)}',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            )
                          else
                            Text(
                              'Custom Amount',
                              style: TextStyle(
                                fontSize: 32,
                                fontWeight: FontWeight.bold,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),

            SizedBox(height: 20),

            // Amount Selection
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(20),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    'Select Amount',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).textTheme.bodyMedium?.color,
                    ),
                  ),
                  const SizedBox(height: 16),

                  // Amount chips
                  Wrap(
                    spacing: 12,
                    runSpacing: 12,
                    children: [
                      _buildAmountChip(10),
                      _buildAmountChip(20),
                      _buildAmountChip(50),
                      _buildAmountChip(100),
                      _buildAmountChip(200),
                      _buildAmountChip(500),
                    ],
                  ),

                  const SizedBox(height: 16),

                  // Custom amount button
                  if (!_isCustomAmount)
                    TextButton(
                      onPressed: _setCustomAmount,
                      child: const Text('Set Custom Amount'),
                    ),

                  // Custom amount input
                  if (_isCustomAmount) ...[
                    const SizedBox(height: 16),
                    TextField(
                      controller: _amountController,
                      keyboardType: TextInputType.number,
                      decoration: const InputDecoration(
                        labelText: 'Enter amount',
                        prefixText: '\$ ',
                        border: OutlineInputBorder(),
                      ),
                      onSubmitted: (value) {
                        final amount = double.tryParse(value);
                        if (amount != null && amount > 0) {
                          _updateAmount(amount);
                          _amountController.clear();
                        }
                      },
                    ),
                    const SizedBox(height: 8),
                    TextButton(
                      onPressed: () {
                        final amount = double.tryParse(_amountController.text);
                        if (amount != null && amount > 0) {
                          _updateAmount(amount);
                          _amountController.clear();
                        }
                      },
                      child: const Text('Apply Amount'),
                    ),
                  ],
                ],
              ),
            ),

            SizedBox(height: 20),

            // Instructions
            Container(
              margin: EdgeInsets.symmetric(horizontal: 20),
              padding: EdgeInsets.all(16),
              decoration: BoxDecoration(
                color: Color(0xffEEF4FF),
                borderRadius: BorderRadius.circular(16),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.info_outline,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      'Share this QR code with others to receive payments. They can scan it using the AmejPay app.',
                      style: TextStyle(
                        fontSize: 13,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                  ),
                ],
              ),
            ),

            const SizedBox(height: 30),
          ],
        ),
      ),
    );
  }

  Widget _buildAmountChip(double amount) {
    final isSelected = !_isCustomAmount && _selectedAmount == amount;
    return FilterChip(
      label: Text('\$${amount.toStringAsFixed(0)}'),
      selected: isSelected,
      onSelected: (selected) {
        if (selected) {
          _updateAmount(amount);
        }
      },
      backgroundColor: Theme.of(context).colorScheme.surfaceVariant,
      selectedColor: Theme.of(context).colorScheme.primary,
      labelStyle: TextStyle(
        color: isSelected ? Colors.white : Colors.black,
        fontWeight: isSelected ? FontWeight.bold : FontWeight.normal,
      ),
      shape: StadiumBorder(
        side: BorderSide(
          color: isSelected
              ? Theme.of(context).colorScheme.primary
              : Theme.of(context).colorScheme.outlineVariant,
        ),
      ),
    );
  }
}
