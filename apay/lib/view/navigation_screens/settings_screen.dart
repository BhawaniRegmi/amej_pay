import 'package:apay/features/kyc/presentation/pages/kyc_wizard_page.dart';
import 'package:apay/features/kyc/presentation/bloc/kyc_bloc.dart';
import 'package:apay/features/kyc/data/repositories/kyc_repository_impl.dart';
import 'package:apay/features/kyc_form/view/kyc_form.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:apay/provider/theme_provider.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/utils/skeleton_loader.dart';
import 'package:apay/view/navigation_screens/scan_screen.dart';
import 'package:apay/view/settings/bio_metric_screen.dart';
import 'package:apay/view/settings/payment_method_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:local_auth/local_auth.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SettingsScreen extends StatefulWidget {
  const SettingsScreen({super.key});

  @override
  State<SettingsScreen> createState() => _SettingsScreenState();
}

class _SettingsScreenState extends State<SettingsScreen> {
  bool pushNotifications = true;
  bool emailReceipts = true;
  bool darkMode = false;
  bool hideBalance = false;
  bool biometricLogin = true;

  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isBiometricAvailable = false;
  String _kycStatus = "Not Started";

  final ApiService _apiService = ApiService();

  bool _isLoadingProfile = true;
  bool _isLoadingPaymentMethods = true;
  String? _errorMessage;

  String _userName = '';
  String _userEmail = '';
  String _userImage = '';
  List<dynamic> _paymentMethods = [];

  @override
  void initState() {
    super.initState();
    _checkBiometricAvailability();
    _loadSettings();
    _loadAllData();
    _loadThemePreference();
  }

  Future<void> _loadAllData() async {
    await Future.wait([_loadProfileData(), _loadPaymentMethods()]);
  }

  Future<void> _loadProfileData() async {
    setState(() => _isLoadingProfile = true);
    try {
      final response = await _apiService.getProfile();
      final author = response['author'] ?? {};
      setState(() {
        _userName = '${author['first_name'] ?? ''} ${author['last_name'] ?? ''}'
            .trim();
        _userEmail = author['email'] ?? '';
        _userImage = author['image'] ?? '';
        _kycStatus = author['kyc_status'] ?? 'Not Started';
        _isLoadingProfile = false;
      });
    } catch (e) {
      setState(() {
        _isLoadingProfile = false;
        _errorMessage = 'Failed to load profile';
      });
    }
  }

  Future<void> _loadPaymentMethods() async {
    setState(() => _isLoadingPaymentMethods = true);
    try {
      final response = await _apiService.getUserBankAccounts();
      setState(() {
        _paymentMethods = response ?? [];
        _isLoadingPaymentMethods = false;
      });
    } catch (e) {
      setState(() => _isLoadingPaymentMethods = false);
    }
  }

  // Check if biometric authentication is available on device
  Future<void> _checkBiometricAvailability() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      setState(() {
        _isBiometricAvailable = isAvailable && isDeviceSupported;
      });
    } catch (e) {
      print("Error checking biometric availability: $e");
      setState(() {
        _isBiometricAvailable = false;
      });
    }
  }

  void _handleBiometricToggle(bool value) async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BiometricLoginScreen()),
    );

    if (result == true) {
      _showSnackBar("Biometric login successful!", isError: false);
    }
  }

  // Load saved theme preference
  void _loadThemePreference() {
    final isDark = ThemeProvider().isDarkMode;
    setState(() {
      darkMode = isDark;
    });
  }

  // Load saved settings
  Future<void> _loadSettings() async {
    try {
      final response = await _apiService.getUserSettings();
      setState(() {
        pushNotifications = response['push_notifications'] ?? true;
        emailReceipts = response['email_receipts'] ?? true;
        darkMode = response['dark_mode'] ?? false;
        hideBalance = response['hide_balance'] ?? false;
      });
    } catch (e) {
      final prefs = await SharedPreferences.getInstance();
      setState(() {
        pushNotifications = prefs.getBool('push_notifications') ?? true;
        emailReceipts = prefs.getBool('email_receipts') ?? true;
        darkMode = prefs.getBool('dark_mode') ?? false;
        hideBalance = prefs.getBool('hide_balance') ?? false;
      });
    }
  }

  Future<void> _updateSetting(String key, bool value) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool(key, value);

    try {
      await _apiService.updateUserSettings(
        pushNotifications: key == 'push_notifications' ? value : null,
        emailReceipts: key == 'email_receipts' ? value : null,
        darkMode: key == 'dark_mode' ? value : null,
        hideBalance: key == 'hide_balance' ? value : null,
      );
    } catch (e) {
      // Silently fail API update, local storage already updated
    }
  }

  // Authenticate with biometrics
  Future<bool> _authenticateWithBiometrics() async {
    try {
      final authenticated = await _localAuth.authenticate(
        localizedReason: 'Verify your identity to continue',
        options: const AuthenticationOptions(
          stickyAuth: true,
          biometricOnly: true,
        ),
      );
      return authenticated;
    } catch (e) {
      print("Biometric authentication error: $e");
      return false;
    }
  }

  // Show Biometric Login Screen
  void _showBiometricLoginScreen() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(builder: (context) => BiometricLoginScreen()),
    );

    if (result == true) {
      _showSnackBar("Biometric login successful!", isError: false);
    }
  }

  // Show Change PIN dialog
  void _showChangePinDialog() {
    final TextEditingController currentPinController = TextEditingController();
    final TextEditingController newPinController = TextEditingController();
    final TextEditingController confirmPinController = TextEditingController();

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setModalState) {
          return AlertDialog(
            title: const Text(
              "Change App PIN",
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            content: SingleChildScrollView(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Text(
                    "Set a new PIN to secure your app",
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                  const SizedBox(height: 20),
                  TextField(
                    controller: currentPinController,
                    obscureText: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Current PIN",
                      hintText: "Enter current PIN",
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                      counterText: "",
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: newPinController,
                    obscureText: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "New PIN",
                      hintText: "Enter new PIN (4-6 digits)",
                      prefixIcon: Icon(Icons.lock_open),
                      border: OutlineInputBorder(),
                      counterText: "",
                    ),
                  ),
                  const SizedBox(height: 16),
                  TextField(
                    controller: confirmPinController,
                    obscureText: true,
                    maxLength: 6,
                    keyboardType: TextInputType.number,
                    decoration: const InputDecoration(
                      labelText: "Confirm New PIN",
                      hintText: "Confirm new PIN",
                      prefixIcon: Icon(Icons.lock_outline),
                      border: OutlineInputBorder(),
                      counterText: "",
                    ),
                  ),
                ],
              ),
            ),
            actions: [
              TextButton(
                onPressed: () => Navigator.pop(context),
                child: Text("Cancel", style: TextStyle(color: Colors.grey)),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(
                  backgroundColor: Theme.of(context).colorScheme.primary,
                ),
                onPressed: () async {
                  // Validate PINs
                  if (currentPinController.text.isEmpty) {
                    _showSnackBar("Please enter current PIN");
                    return;
                  }

                  // Verify current PIN
                  final prefs = await SharedPreferences.getInstance();
                  final savedPin = prefs.getString('app_pin');
                  if (savedPin != null &&
                      currentPinController.text != savedPin) {
                    _showSnackBar("Current PIN is incorrect");
                    return;
                  }

                  if (newPinController.text.length < 4) {
                    _showSnackBar("PIN must be at least 4 digits");
                    return;
                  }

                  if (newPinController.text.length > 6) {
                    _showSnackBar("PIN must be at most 6 digits");
                    return;
                  }

                  if (newPinController.text != confirmPinController.text) {
                    _showSnackBar("New PIN and confirm PIN do not match");
                    return;
                  }

                  // Save new PIN
                  await prefs.setString('app_pin', newPinController.text);

                  Navigator.pop(context);
                  _showSnackBar("PIN changed successfully!", isError: false);
                },
                child: const Text(
                  "Change PIN",
                  style: TextStyle(color: Colors.white),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  // Navigate to KYC Verification Screen
  void _navigateToKYC() async {
    final result = await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => BlocProvider(
          create: (context) => KycBloc(repository: KycRepositoryImpl()),
          child: const KycWizardPage(),
        ),
      ),
    );

    // Refresh KYC status when returning from KYC screen
    if (result == true) {
      await _loadProfileData();
    }
  }

  // Get color for KYC status
  Color _getKYCStatusColor() {
    switch (_kycStatus) {
      case "Verified":
        return Colors.green;
      case "Pending":
        return Colors.orange;
      case "Rejected":
        return Colors.red;
      default:
        return Colors.grey;
    }
  }

  // Show snackbar message
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  // Navigate to Personal Information screen
  void _navigateToPersonalInfo() {
    _showSnackBar("Personal Information - Coming soon", isError: false);
  }

  // Navigate to Payment Methods screen
  void _navigateToPaymentMethods() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const PaymentMethodsScreenPlaceholder(),
      ),
    );
  }

  // Navigate to Linked Accounts screen
  void _navigateToLinkedAccounts() {
    _showSnackBar("Linked Accounts - Coming soon", isError: false);
  }

  // Navigate to Transaction Limits screen
  void _navigateToTransactionLimits() {
    _showSnackBar("Transaction Limits - Coming soon", isError: false);
  }

  // Navigate to Help Center
  void _navigateToHelpCenter() {
    _showSnackBar("Help Center - Coming soon", isError: false);
  }

  // Navigate to About screen
  void _navigateToAbout() {
    _showSnackBar("About AmejPay - Coming soon", isError: false);
  }

  // Edit profile
  void _editProfile() {
    _showSnackBar("Edit Profile - Coming soon", isError: false);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      backgroundColor: theme.scaffoldBackgroundColor,
      body: SafeArea(
        child: Column(
          children: [
            /// Top AppBar
            Container(
              color: theme.cardTheme.color ?? Colors.white,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  IconButton(
                    icon: Icon(
                      Icons.arrow_back,
                      color: theme.iconTheme.color,
                      size: 22,
                    ),
                    onPressed: () {
                      Navigator.pop(context);
                    },
                  ),
                  Text("Settings", style: theme.textTheme.titleLarge),
                  const SizedBox(width: 48),
                ],
              ),
            ),
            const Divider(height: 1),

            Expanded(
              child: SingleChildScrollView(
                child: Column(
                  children: [
                    const SizedBox(height: 8),

                    // Profile Section
                    _buildProfileSection(),

                    const SizedBox(height: 14),

                    /// VERIFICATION Section
                    _sectionTitle("VERIFICATION"),
                    _buildMenuContainer(
                      children: [
                        _buildMenuTile(
                          icon: Icons.verified_user,
                          title: "KYC Verification",
                          subtitle: _getKYCStatusSubtitle(),
                          //  onTap: _navigateToKYC,             KycFormScreen
                          onTap: () {
                            // Within your button's onPressed callback:
                            Navigator.push(
                              context,
                              MaterialPageRoute(
                                builder: (context) => KycFormScreen(),
                              ),
                            );
                          },
                          trailingWidget: Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: _getKYCStatusColor().withOpacity(0.1),
                              borderRadius: BorderRadius.circular(12),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Container(
                                  width: 6,
                                  height: 6,
                                  decoration: BoxDecoration(
                                    color: _getKYCStatusColor(),
                                    shape: BoxShape.circle,
                                  ),
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  _kycStatus,
                                  style: TextStyle(
                                    color: _getKYCStatusColor(),
                                    fontSize: 12,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    /// ACCOUNT Section
                    // _sectionTitle("ACCOUNT"),
                    // _buildMenuContainer(
                    //   children: [
                    //     _buildMenuTile(
                    //       icon: Icons.person_outline,
                    //       title: "Personal Information",
                    //       onTap: _navigateToPersonalInfo,
                    //     ),

                    //   ],
                    // ),

                    // const SizedBox(height: 22),

                    /// PREFERENCES Section
                    _sectionTitle("PREFERENCES"),
                    _buildMenuContainer(
                      children: [
                        _buildSwitchTile(
                          icon: Icons.notifications_none,
                          title: "Push Notifications",
                          value: pushNotifications,
                          onChanged: (value) async {
                            setState(() {
                              pushNotifications = value;
                            });
                            await _updateSetting('push_notifications', value);
                          },
                        ),
                        _divider(),
                        // _buildSwitchTile(
                        //   icon: Icons.mail_outline,
                        //   title: "Email Receipts",
                        //   value: emailReceipts,
                        //   onChanged: (value) async {
                        //     setState(() {
                        //       emailReceipts = value;
                        //     });
                        //     await _updateSetting('email_receipts', value);
                        //   },
                        // ),
                        // _divider(),
                        _buildSwitchTile(
                          icon: Icons.dark_mode_outlined,
                          title: "Dark Mode",
                          value: darkMode,
                          onChanged: (value) async {
                            setState(() {
                              darkMode = value;
                            });
                            await _updateSetting('dark_mode', value);
                            // Apply theme change globally
                            await ThemeProvider().setDarkMode(value);
                          },
                        ),
                        // _divider(),
                        // _buildSwitchTile(
                        //   icon: Icons.visibility_off_outlined,
                        //   title: "Hide Balance on Launch",
                        //   value: hideBalance,
                        //   onChanged: (value) async {
                        //     setState(() {
                        //       hideBalance = value;
                        //     });
                        //     await _updateSetting('hide_balance', value);
                        //   },
                        // ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    /// SECURITY Section
                    _sectionTitle("SECURITY"),
                    _buildMenuContainer(
                      children: [
                        _buildMenuTile(
                          icon: Icons.fingerprint,
                          title: "Biometric Login",
                          onTap: biometricLogin
                              ? _showBiometricLoginScreen
                              : null,
                          trailingWidget: Switch(
                            value: biometricLogin,
                            onChanged: _handleBiometricToggle,
                            activeColor: Colors.white,
                            activeTrackColor: Theme.of(
                              context,
                            ).colorScheme.primary,
                          ),
                          subtitle: !_isBiometricAvailable
                              ? "Biometric not available"
                              : null,
                        ),
                        _divider(),
                        _buildMenuTile(
                          icon: Icons.lock_outline,
                          title: "Change Security PIN",
                          //  onTap: _showChangePinDialog,
                        ),
                        _divider(),
                        _buildMenuTile(
                          icon: Icons.shield_outlined,
                          title: "Transaction Limits",
                          onTap: _navigateToTransactionLimits,
                        ),
                      ],
                    ),

                    const SizedBox(height: 22),

                    /// SUPPORT Section
                    _sectionTitle("SUPPORT"),
                    _buildMenuContainer(
                      children: [
                        _buildMenuTile(
                          icon: Icons.help_outline,
                          title: "Help Center",
                          onTap: _navigateToHelpCenter,
                        ),
                        _divider(),
                        _buildMenuTile(
                          icon: Icons.info_outline,
                          title: "About AmejPay",
                          showArrow: false,
                          trailingText: "v2.4.1",
                          onTap: _navigateToAbout,
                        ),
                      ],
                    ),

                    const SizedBox(height: 24),

                    /// Logout Button
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16),
                      child: GestureDetector(
                        onTap: () async {
                          await _showLogoutDialog();
                        },
                        child: Container(
                          width: double.infinity,
                          height: 52,
                          decoration: BoxDecoration(
                            color: const Color(0xffFFF1F2),
                            borderRadius: BorderRadius.circular(16),
                          ),
                          child: const Center(
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.logout,
                                  color: Color(0xffE11D48),
                                  size: 20,
                                ),
                                SizedBox(width: 8),
                                Text(
                                  "Log Out",
                                  style: TextStyle(
                                    color: Color(0xffE11D48),
                                    fontSize: 17,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ),

                    const SizedBox(height: 20),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  String _getKYCStatusSubtitle() {
    switch (_kycStatus) {
      case "Verified":
        return "Your identity has been verified";
      case "Pending":
        return "Verification in progress";
      case "Rejected":
        return "Verification failed - Please resubmit";
      default:
        return "Verify your identity to unlock all features";
    }
  }

  // Show logout confirmation dialog
  Future<void> _showLogoutDialog() async {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Log Out"),
        content: const Text("Are you sure you want to log out?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () async {
              // Clear user session
              final prefs = await SharedPreferences.getInstance();
              await prefs.setBool('is_logged_in', false);
              Navigator.pop(context);
              // Navigate to login screen or exit app
              SystemNavigator.pop();
            },
            child: const Text("Log Out", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuContainer({required List<Widget> children}) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16),
      child: Container(
        decoration: BoxDecoration(
          color: Theme.of(context).cardTheme.color ?? Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(children: children),
      ),
    );
  }

  BoxDecoration get _iconCircleDecoration => BoxDecoration(
    color: Theme.of(context).brightness == Brightness.dark
        ? Color(0xff2D3548)
        : Theme.of(context).colorScheme.surfaceVariant,
    shape: BoxShape.circle,
  );

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    bool showArrow = true,
    String? trailingText,
    Widget? trailingWidget,
    String? subtitle,
    VoidCallback? onTap,
  }) {
    final theme = Theme.of(context);
    return InkWell(
      onTap: onTap,
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: _iconCircleDecoration,
          child: Icon(icon, color: theme.iconTheme.color, size: 20),
        ),
        title: Text(
          title,
          style: TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: theme.textTheme.bodyMedium?.color,
          ),
        ),
        subtitle: subtitle != null
            ? Text(
                subtitle,
                style: TextStyle(
                  fontSize: 12,
                  color: theme.textTheme.bodySmall?.color,
                ),
              )
            : null,
        trailing:
            trailingWidget ??
            (showArrow
                ? Icon(
                    Icons.chevron_right,
                    color: theme.textTheme.bodySmall?.color,
                    size: 20,
                  )
                : (trailingText != null
                      ? Text(
                          trailingText,
                          style: TextStyle(
                            color: theme.textTheme.bodySmall?.color,
                            fontSize: 14,
                          ),
                        )
                      : null)),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
    String? subtitle,
  }) {
    final theme = Theme.of(context);
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: _iconCircleDecoration,
        child: Icon(icon, color: theme.iconTheme.color, size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: theme.textTheme.bodyMedium?.color,
        ),
      ),
      subtitle: subtitle != null
          ? Text(
              subtitle,
              style: TextStyle(
                fontSize: 12,
                color: theme.textTheme.bodySmall?.color,
              ),
            )
          : null,
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _divider() {
    return Divider(height: 1, color: Theme.of(context).dividerTheme.color);
  }

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: TextStyle(
            color: Theme.of(context).textTheme.bodySmall?.color,
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  Widget _buildProfileSection() {
    return Container(
      width: double.infinity,
      color: Theme.of(context).cardTheme.color ?? Colors.white,
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      child: _isLoadingProfile
          ? _buildProfileSkeleton()
          : _buildProfileContent(),
    );
  }

  Widget _buildProfileSkeleton() {
    return Row(
      children: [
        const CircleSkeleton(size: 52),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: const [
              SkeletonLoader(height: 16, width: 140),
              SizedBox(height: 8),
              SkeletonLoader(height: 12, width: 180),
            ],
          ),
        ),
        const SkeletonLoader(height: 32, width: 60),
      ],
    );
  }

  Widget _buildProfileContent() {
    return Row(
      children: [
        Stack(
          children: [
            CircleAvatar(
              radius: 26,
              backgroundImage: _userImage.isNotEmpty
                  ? NetworkImage(_userImage)
                  : NetworkImage('https://i.pravatar.cc/300?img=12'),
            ),
            Positioned(
              right: -1,
              bottom: -1,
              child: GestureDetector(
                onTap: _editProfile,
                child: Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: Theme.of(context).colorScheme.primary,
                    shape: BoxShape.circle,
                    border: Border.all(color: Colors.white, width: 1.5),
                  ),
                  child: const Icon(
                    Icons.camera_alt,
                    color: Colors.white,
                    size: 11,
                  ),
                ),
              ),
            ),
          ],
        ),
        SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                _userName.isNotEmpty ? _userName : 'User',
                style: TextStyle(
                  fontSize: 17,
                  fontWeight: FontWeight.w700,
                  color: Theme.of(context).textTheme.titleMedium?.color,
                ),
              ),
              SizedBox(height: 2),
              Text(
                _userEmail.isNotEmpty ? _userEmail : '',
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 13,
                  color: Theme.of(context).textTheme.bodySmall?.color,
                ),
              ),
            ],
          ),
        ),
        // GestureDetector(
        //   onTap: _editProfile,
        //   child: Container(
        //     padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 7),
        //     decoration: BoxDecoration(
        //       color: const Color(0xffEEF4FF),
        //       borderRadius: BorderRadius.circular(20),
        //     ),
        //     child: const Text(
        //       "Edit",
        //       style: TextStyle(
        //         color: Color(0xff0F67B1),
        //         fontWeight: FontWeight.w600,
        //         fontSize: 13,
        //       ),
        //     ),
        //   ),
        // ),
      ],
    );
  }

  Widget _buildPaymentMethodsBadge() {
    if (_isLoadingPaymentMethods) {
      return SkeletonLoader(height: 24, width: 40);
    }
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Text(
        '${_paymentMethods.length}',
        style: const TextStyle(
          color: Color(0xff64748B),
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
    );
  }
}
