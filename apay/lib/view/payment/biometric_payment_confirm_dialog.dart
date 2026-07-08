import 'package:apay/presentation/controllers/auth_controller.dart';
import 'package:apay/service/biometric_service.dart';
import 'package:apay/service/biometric_auth_manager.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:local_auth/local_auth.dart';

enum PaymentConfirmResult { success, failed, cancelled }

class BiometricPaymentConfirmDialog extends StatefulWidget {
  final double amount;
  final String currencySymbol;
  final String recipientName;
  final String? note;
  final VoidCallback? onSuccess;
  final Function(String error)? onError;

 BiometricPaymentConfirmDialog({
    super.key,
    required this.amount,
    required this.currencySymbol,
    required this.recipientName,
    this.note,
    this.onSuccess,
    this.onError,
  });

  static Future<PaymentConfirmResult> show({
    required BuildContext context,
    required double amount,
    required String currencySymbol,
    required String recipientName,
    String? note,
    VoidCallback? onSuccess,
    Function(String error)? onError,
  }) async {
    final result = await showDialog<PaymentConfirmResult>(
      context: context,
      barrierDismissible: false,
      builder: (context) => BiometricPaymentConfirmDialog(
        amount: amount,
        currencySymbol: currencySymbol,
        recipientName: recipientName,
        note: note,
        onSuccess: onSuccess,
        onError: onError,
      ),
    );
    return result ?? PaymentConfirmResult.cancelled;
  }

  @override
  State<BiometricPaymentConfirmDialog> createState() =>
      _BiometricPaymentConfirmDialogState();
}

class _BiometricPaymentConfirmDialogState
    extends State<BiometricPaymentConfirmDialog>
    with SingleTickerProviderStateMixin {
  final AuthController _authController = Get.find<AuthController>();
  final BiometricService _biometricService = BiometricService();
  final BiometricAuthManager _biometricAuthManager = BiometricAuthManager();

  late AnimationController _animationController;
  late Animation<double> _scaleAnimation;

  bool _isLoading = false;
  bool _showMpinFallback = false;
  bool _showPasswordFallback = false;
  String? _errorMessage;
  String _biometricType = 'Biometric';

  final TextEditingController _mpinController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscureMpin = true;
  bool _obscurePassword = true;

  @override
  void initState() {
    super.initState();

    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 300),
    );

    _scaleAnimation = Tween<double>(begin: 0.8, end: 1.0).animate(
      CurvedAnimation(parent: _animationController, curve: Curves.easeOutBack),
    );

    _animationController.forward();

    _checkBiometricType();
    _attemptBiometricAuth();
  }

  Future<void> _checkBiometricType() async {
    final type = await _biometricService.getAvailableBiometricType();
    setState(() {
      switch (type) {
        case BiometricType.face:
          _biometricType = 'Face ID';
          break;
        case BiometricType.fingerprint:
          _biometricType = 'Fingerprint';
          break;
        case BiometricType.iris:
          _biometricType = 'Iris';
          break;
        default:
          _biometricType = 'Biometric';
      }
    });
  }

  Future<void> _attemptBiometricAuth() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final authenticated = await _authController.authenticateForPayment(
        '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
      );

      if (authenticated) {
        if (mounted) {
          Navigator.pop(context, PaymentConfirmResult.success);
        }
      } else {
        setState(() {
          _showMpinFallback = true;
          _errorMessage = 'Biometric authentication failed';
        });
      }
    } catch (e) {
      setState(() {
        _showMpinFallback = true;
        _errorMessage = 'Authentication error';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyMpin() async {
    if (_mpinController.text.length != 6) {
      setState(() {
        _errorMessage = 'Please enter a 6-digit MPIN';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final isValid = await _biometricAuthManager.verifyMpinForBiometric(
        _mpinController.text,
      );

      if (isValid) {
        if (mounted) {
          Navigator.pop(context, PaymentConfirmResult.success);
        }
      } else {
        setState(() {
          _errorMessage = 'Invalid MPIN';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Verification failed';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  Future<void> _verifyPassword() async {
    if (_passwordController.text.isEmpty) {
      setState(() {
        _errorMessage = 'Please enter your password';
      });
      return;
    }

    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    try {
      final result = await _authController.loginWithEmailPassword(
        '',
        _passwordController.text,
      );

      if (result['success']) {
        if (mounted) {
          Navigator.pop(context, PaymentConfirmResult.success);
        }
      } else {
        setState(() {
          _errorMessage = result['message'] ?? 'Invalid password';
        });
      }
    } catch (e) {
      setState(() {
        _errorMessage = 'Verification failed';
      });
    } finally {
      setState(() {
        _isLoading = false;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(24)),
      elevation: 0,
      backgroundColor: Colors.transparent,
      child: ScaleTransition(
        scale: _scaleAnimation,
        child: Container(
          width: MediaQuery.of(context).size.width * 0.9,
          constraints: const BoxConstraints(maxWidth: 400),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(24),
            boxShadow: [
              BoxShadow(
                color: Colors.black.withOpacity(0.1),
                blurRadius: 20,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              _buildHeader(),
              _buildAmountInfo(),
              if (_errorMessage != null) _buildErrorMessage(),
              if (_showMpinFallback) _buildMpinInput(),
              if (!_showMpinFallback && !_showPasswordFallback)
                _buildBiometricButton(),
              if (_showMpinFallback) _buildMpinSubmitButton(),
              _buildCancelButton(),
              const SizedBox(height: 16),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(24),
 decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary],
        ),
        borderRadius: BorderRadius.only(
          topLeft: Radius.circular(24),
          topRight: Radius.circular(24),
        ),
      ),
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.all(16),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.2),
              shape: BoxShape.circle,
            ),
            child: const Icon(
              Icons.lock_outline,
              color: Colors.white,
              size: 32,
            ),
          ),
          const SizedBox(height: 12),
          const Text(
            'Confirm Payment',
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: Colors.white,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildAmountInfo() {
    return Padding(
 padding: EdgeInsets.all(24),
      child: Column(
        children: [
          Text(
            'You are about to send',
            style: TextStyle(fontSize: 14, color: Colors.grey.shade600),
          ),
 SizedBox(height: 8),
          Text(
            '${widget.currencySymbol}${widget.amount.toStringAsFixed(2)}',
 style: TextStyle(
              fontSize: 36,
              fontWeight: FontWeight.bold,
              color: Theme.of(context).textTheme.bodyMedium?.color,
            ),
          ),
 SizedBox(height: 8),
          Text(
            'to ${widget.recipientName}',
 style: TextStyle(fontSize: 16, color: Theme.of(context).textTheme.bodySmall?.color),
          ),
          if (widget.note != null && widget.note!.isNotEmpty) ...[
            const SizedBox(height: 8),
            Container(
              padding: const EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: const Color(0xffF3F4F6),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                widget.note!,
                style: TextStyle(
                  fontSize: 14,
                  color: Colors.grey.shade600,
                  fontStyle: FontStyle.italic,
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: Colors.red.shade50,
          borderRadius: BorderRadius.circular(8),
        ),
        child: Row(
          children: [
            Icon(Icons.error_outline, color: Colors.red.shade700, size: 20),
            const SizedBox(width: 8),
            Expanded(
              child: Text(
                _errorMessage!,
                style: TextStyle(color: Colors.red.shade700, fontSize: 14),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildBiometricButton() {
    return Padding(
 padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          Container(
            width: 80,
            height: 80,
            decoration: BoxDecoration(
 gradient: LinearGradient(
                colors: [Theme.of(context).colorScheme.primary, Theme.of(context).colorScheme.primary],
              ),
              shape: BoxShape.circle,
              boxShadow: [
                BoxShadow(
                  color: Theme.of(context).colorScheme.primary.withOpacity(0.3),
                  blurRadius: 12,
                  offset: const Offset(0, 6),
                ),
              ],
            ),
            child: Icon(
              _biometricType == 'Face ID' ? Icons.face : Icons.fingerprint,
              size: 40,
              color: Colors.white,
            ),
          ),
 SizedBox(height: 16),
          if (_isLoading)
 SizedBox(
              height: 48,
              child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
            )
          else
            SizedBox(
              width: double.infinity,
              height: 48,
              child: ElevatedButton.icon(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                onPressed: _attemptBiometricAuth,
                icon: Icon(
                  _biometricType == 'Face ID' ? Icons.face : Icons.fingerprint,
                  color: Colors.white,
                ),
                label: Text(
                  'Confirm with $_biometricType',
                  style: const TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
 SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                _showMpinFallback = true;
                _errorMessage = null;
              });
            },
            child: Text(
              'Use MPIN Instead',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMpinInput() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          TextField(
            controller: _mpinController,
            obscureText: _obscureMpin,
            maxLength: 6,
            keyboardType: TextInputType.number,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 24,
              fontWeight: FontWeight.bold,
              letterSpacing: 8,
            ),
            inputFormatters: [
              FilteringTextInputFormatter.digitsOnly,
              LengthLimitingTextInputFormatter(6),
            ],
            decoration: InputDecoration(
              hintText: '******',
              counterText: '',
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              prefixIcon: const Icon(Icons.pin_outlined),
              suffixIcon: IconButton(
                icon: Icon(
                  _obscureMpin ? Icons.visibility_off : Icons.visibility,
                  color: Colors.grey,
                ),
                onPressed: () => setState(() => _obscureMpin = !_obscureMpin),
              ),
              filled: true,
              fillColor: Colors.grey.shade50,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMpinSubmitButton() {
    return Padding(
 padding: EdgeInsets.symmetric(horizontal: 24),
      child: Column(
        children: [
          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: Theme.of(context).colorScheme.primary,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
              onPressed: _isLoading ? null : _verifyMpin,
              child: _isLoading
                  ? const SizedBox(
                      height: 24,
                      width: 24,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                  : const Text(
                      'Confirm with MPIN',
                      style: TextStyle(
                        color: Colors.white,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
            ),
          ),
 SizedBox(height: 12),
          TextButton(
            onPressed: () {
              setState(() {
                _showMpinFallback = false;
                _showPasswordFallback = true;
                _errorMessage = null;
              });
            },
            child: Text(
              'Use Password Instead',
              style: TextStyle(
                color: Theme.of(context).colorScheme.primary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildCancelButton() {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24),
      child: TextButton(
        onPressed: () {
          Navigator.pop(context, PaymentConfirmResult.cancelled);
        },
        child: Text(
          'Cancel',
          style: TextStyle(
            color: Colors.grey.shade600,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _animationController.dispose();
    _mpinController.dispose();
    _passwordController.dispose();
    super.dispose();
  }
}
