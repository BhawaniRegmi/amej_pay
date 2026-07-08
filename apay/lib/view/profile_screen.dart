// lib/view/profile_screen.dart
import 'package:apay/data/datasources/cache_service.dart';
import 'package:apay/model/profile_model.dart';
import 'package:apay/service/api_service.dart';
import 'package:apay/service/shared_preference.dart';
import 'package:apay/view/auth/biometric_setup_screen.dart';
import 'package:apay/utils/skeleton_loader.dart';
import 'package:dio/dio.dart';

import 'package:apay/view/home_screen.dart';
import 'package:apay/view/login_screen.dart';
import 'package:apay/view/mpin_screen.dart';
import 'package:apay/view/navigation_screens/settings_screen.dart';
import 'package:apay/view/payment/load_fund.dart';
import 'package:apay/view/payment/payment_request.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get_connect/http/src/exceptions/exceptions.dart';
import 'package:image_picker/image_picker.dart';
import 'package:local_auth/local_auth.dart';
import 'dart:io';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen>
    with AutomaticKeepAliveClientMixin {
  // ============ STATE ============
  bool notificationEnabled = true;
  bool biometricEnabled = false;
  bool _isLoading = true;
  bool _isUpdating = false;
  ProfileModel? _profileData;
  String? _errorMessage;

  // Controllers
  late TextEditingController _firstNameController;
  late TextEditingController _middleNameController;
  late TextEditingController _lastNameController;

  // Image picker
  File? _selectedImage;
  final ImagePicker _picker = ImagePicker();
  bool _isUploadingImage = false;

  // Biometric
  final LocalAuthentication _localAuth = LocalAuthentication();
  bool _isBiometricAvailable = false;
  String _biometricType = "Biometric";

  // Services
  late ApiService _apiService;
  late PreferencesService _prefs;

  @override
  bool get wantKeepAlive => true;

  // ============ LIFECYCLE ============
  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _prefs = PreferencesService();
    _firstNameController = TextEditingController();
    _middleNameController = TextEditingController();
    _lastNameController = TextEditingController();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      _loadAllData();
    });
  }

  @override
  void dispose() {
    _firstNameController.dispose();
    _middleNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  // ============ DATA LOADING ============
  Future<void> _loadAllData() async {
    setState(() {
      _isLoading = true;
      _errorMessage = null;
    });

    await Future.wait([_loadProfile(), _loadSettings()]);

    setState(() {
      _isLoading = false;
    });
  }

  Future<void> _loadProfile() async {
    try {
      final response = await _apiService.getProfile();
      final profile = ProfileModel.fromJson(response);
      if (mounted) {
        setState(() {
          _profileData = profile;
          _firstNameController.text = profile.author.firstName;
          _middleNameController.text = profile.author.middleName;
          _lastNameController.text = profile.author.lastName;
        });
      }
    } on UnauthorizedException {
      if (!mounted) return;
      await _handleSessionExpired();
      setState(() {
        _errorMessage = 'Session expired. Please login again.';
      });
    } on DioException catch (e) {
      if (!mounted) return;
      String message;
      if (e.response?.statusCode == 401) {
        message = 'Session expired. Please login again.';
        await _handleSessionExpired();
      } else {
        message = _getErrorMessage(e);
      }
      setState(() {
        _errorMessage = message;
      });
    } catch (e) {
      if (!mounted) return;
      setState(() {
        _errorMessage = _getGenericErrorMessage(e);
      });
    }
  }

  String _getErrorMessage(DioException e) {
    if (e.response?.data is Map) {
      final data = e.response?.data;
      return data['message'] ??
          data['error'] ??
          data['detail'] ??
          'Failed to load profile';
    }
    switch (e.type) {
      case DioExceptionType.connectionTimeout:
        return 'Connection timeout. Please check your internet.';
      case DioExceptionType.receiveTimeout:
        return 'Server took too long to respond.';
      case DioExceptionType.connectionError:
        return 'No internet connection.';
      default:
        return 'Failed to load profile. Please try again.';
    }
  }

  String _getGenericErrorMessage(dynamic e) {
    final message = e.toString();
    if (message.contains('Session expired')) return message;
    if (message.contains('401')) return 'Session expired. Please login again.';
    if (message.contains('connection')) return 'No internet connection.';
    return 'Something went wrong. Please try again.';
  }

  Future<void> _handleSessionExpired() async {
    await _prefs.clearSession();
    if (mounted) {
      Navigator.of(context).pushNamedAndRemoveUntil('/login', (route) => false);
    }
  }

  Future<void> _loadSettings() async {
    notificationEnabled = await _prefs.getNotificationsEnabled();
    biometricEnabled = await _prefs.getBiometricEnabled();
    await _checkBiometricAvailability();
  }

  // ============ REFRESH ============
  Future<void> _refreshData() async {
    await _loadProfile();
  }

  // ============ PROFILE UPDATE ============
  Future<void> _updateProfile(BuildContext dialogContext) async {
    if (_firstNameController.text.trim().isEmpty) {
      _showSnackBar('First name cannot be empty');
      return;
    }

    setState(() => _isUpdating = true);

    try {
      final response = await _apiService.updateProfile(
        firstName: _firstNameController.text.trim(),
        middleName: _middleNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
      );

      final updatedProfile = _profileData!.copyWith(
        author: _profileData!.author.copyWith(
          firstName: response['first_name'],
          middleName: response['middle_name'],
          lastName: response['last_name'],
          fullName: '${response['first_name']} ${response['last_name']}',
        ),
      );

      setState(() {
        _profileData = updatedProfile;
        _isUpdating = false;
      });

      _showSnackBar('Profile updated successfully!', isError: false);
      Navigator.pop(dialogContext);
    } catch (e) {
      setState(() => _isUpdating = false);
      _showSnackBar('Failed to update profile: ${e.toString()}');
    }
  }

  // ============ IMAGE UPLOAD ============
  Future<void> _uploadImage(StateSetter setDialogState) async {
    if (_selectedImage == null) return;

    try {
      final response = await _apiService.updateProfileImage(_selectedImage!);
      if (response['image'] != null) {
        final updatedProfile = _profileData!.copyWith(
          author: _profileData!.author.copyWith(image: response['image']),
        );

        setDialogState(() {
          _profileData = updatedProfile;
          _isUploadingImage = false;
        });

        setState(() {
          _profileData = updatedProfile;
        });

        _showSnackBar('Profile picture updated successfully!', isError: false);
      }
    } catch (e) {
      setDialogState(() => _isUploadingImage = false);
      _showSnackBar('Failed to update image: ${e.toString()}');
    }
  }

  // ============ LOGOUT ============
  Future<void> _logout() async {
    // Clear all caches, tokens and session
    final apiService = ApiService();
    final cacheService = CacheService();
    await apiService.clearTokens();
    await cacheService.clearAllCache();
    await _prefs.clearSession();

    if (mounted) {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(builder: (context) => LoginScreen()),
        (route) => false,
      );
    }
  }

  Future<void> _showLogoutDialog() async {
    showDialog(
      context: context,
      barrierDismissible: false,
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
            onPressed: () {
              Navigator.pop(context);
              _logout();
            },
            child: const Text(
              "Log Out",
              style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold),
            ),
          ),
        ],
      ),
    );
  }

  // ============ SETTINGS ============
  Future<void> _toggleNotifications(bool value) async {
    setState(() => notificationEnabled = value);
    await _prefs.saveNotificationsEnabled(value);
  }

  Future<void> _toggleBiometric(bool value) async {
    if (value && _isBiometricAvailable) {
      final result = await Navigator.push<bool>(
        context,
        MaterialPageRoute(builder: (context) => BiometricSetupScreen()),
      );
      if (result == true) {
        setState(() => biometricEnabled = true);
        await _prefs.saveBiometricEnabled(true);
        _showSnackBar("Biometric login enabled!", isError: false);
      }
    } else if (!value) {
      setState(() => biometricEnabled = false);
      await _prefs.saveBiometricEnabled(false);
    }
  }

  // ============ BIOMETRIC ============
  Future<void> _checkBiometricAvailability() async {
    try {
      final isAvailable = await _localAuth.canCheckBiometrics;
      final isDeviceSupported = await _localAuth.isDeviceSupported();
      final availableBiometrics = await _localAuth.getAvailableBiometrics();

      setState(() {
        _isBiometricAvailable = isAvailable && isDeviceSupported;
      });

      if (_isBiometricAvailable) {
        if (availableBiometrics.contains(BiometricType.face)) {
          _biometricType = "Face ID";
        } else if (availableBiometrics.contains(BiometricType.fingerprint)) {
          _biometricType = "Fingerprint";
        }
      }
    } catch (e) {
      setState(() => _isBiometricAvailable = false);
    }
  }

  // ============ UI HELPERS ============
  void _showSnackBar(String message, {bool isError = true}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: isError ? Colors.red : Colors.green,
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<bool> _onWillPop() async {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (context) => const HomeScreen()),
    );
    return false;
  }

  // ============ BUILD ============
  @override
  Widget build(BuildContext context) {
    super.build(context);

    if (_isLoading) {
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        appBar: AppBar(
          elevation: 0,
          automaticallyImplyLeading: false,
          title: const Text(
            "Profile",
            style: TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.w700,
              color: Color(0xff1F2937),
            ),
          ),
          actions: [
            IconButton(
              icon: const Icon(Icons.settings, color: Color(0xff1F2937)),
              onPressed: () {},
            ),
          ],
        ),
        body: ProfileSkeleton(),
      );
    }

    if (_errorMessage != null && _profileData == null) {
      final isSessionExpired =
          _errorMessage!.contains('Session expired') ||
          _errorMessage!.contains('401');
      return Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: Center(
          child: Padding(
            padding: const EdgeInsets.all(32),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(
                  isSessionExpired ? Icons.lock_outline : Icons.error_outline,
                  size: 64,
                  color: isSessionExpired ? Colors.orange : Colors.red,
                ),
                const SizedBox(height: 24),
                Text(
                  isSessionExpired ? 'Session Expired' : 'Something went wrong',
                  style: const TextStyle(
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                    color: Color(0xff1F2937),
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  _errorMessage!,
                  style: TextStyle(fontSize: 14, color: Colors.grey[600]),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                if (isSessionExpired)
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: () {
                        Navigator.of(
                          context,
                        ).pushNamedAndRemoveUntil('/login', (route) => false);
                      },
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Go to Login',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  )
                else
                  SizedBox(
                    width: double.infinity,
                    child: ElevatedButton(
                      onPressed: _loadAllData,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Theme.of(context).colorScheme.primary,
                        padding: const EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(8),
                        ),
                      ),
                      child: const Text(
                        'Try Again',
                        style: TextStyle(color: Colors.white, fontSize: 16),
                      ),
                    ),
                  ),
                const SizedBox(height: 12),
                TextButton(
                  onPressed: () {
                    Navigator.pushReplacement(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const HomeScreen(),
                      ),
                    );
                  },
                  child: const Text('Go Back'),
                ),
              ],
            ),
          ),
        ),
      );
    }

    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: RefreshIndicator(
          onRefresh: _refreshData,
          child: SingleChildScrollView(
            physics: AlwaysScrollableScrollPhysics(),
            child: Column(
              children: [
                // AppBar
                Container(
                  color: Theme.of(context).cardTheme.color ?? Colors.white,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      IconButton(
                        icon: const Icon(
                          Icons.arrow_back,
                          color: Color(0xff1F2937),
                          size: 22,
                        ),
                        onPressed: _onWillPop,
                      ),
                      const Text(
                        "Profile",
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.w700,
                          color: Color(0xff1F2937),
                        ),
                      ),
                      IconButton(
                        icon: const Icon(
                          Icons.settings,
                          color: Color(0xff1F2937),
                          size: 22,
                        ),
                        onPressed: () {
                          Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => const SettingsScreen(),
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                ),
                const Divider(height: 1),

                // Profile Section
                Container(
                  width: double.infinity,
                  color: Colors.white,
                  padding: const EdgeInsets.symmetric(vertical: 24),
                  child: Column(
                    children: [
                      CircleAvatar(
                        radius: 45,
                        backgroundImage: NetworkImage(
                          _profileData!.author.image.isNotEmpty
                              ? _profileData!.author.image
                              : 'https://images.unsplash.com/photo-1500648767791-00dcc994a43e',
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 20,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xffE8F0FE),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: InkWell(
                          onTap: _showEditProfileDialog,
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: Theme.of(context).colorScheme.primary,
                              ),
                              const SizedBox(width: 8),
                              Text(
                                'Edit Profile',
                                style: TextStyle(
                                  color: Theme.of(context).colorScheme.primary,
                                  fontSize: 14,
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      Text(
                        _profileData!.author.getDisplayName(),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                          color: Color(0xff1F2937),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _profileData!.author.email,
                        style: const TextStyle(
                          fontSize: 14,
                          color: Color(0xff64748B),
                        ),
                      ),
                      const SizedBox(height: 16),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 18,
                          vertical: 10,
                        ),
                        decoration: BoxDecoration(
                          color: Color(0xffEEF4FF),
                          borderRadius: BorderRadius.circular(30),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_user_outlined,
                              color: Theme.of(context).colorScheme.primary,
                              size: 18,
                            ),
                            SizedBox(width: 6),
                            Text(
                              "Verified Account",
                              style: TextStyle(
                                color: Theme.of(context).colorScheme.primary,
                                fontWeight: FontWeight.w600,
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
                SizedBox(height: 14),

                // Stats Cards
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Row(
                    children: [
                      Expanded(
                        child: _buildStatsCard(
                          icon: Icons.account_balance_wallet,
                          iconBg: Color(0xffEAF4FF),
                          iconColor: Theme.of(context).colorScheme.primary,
                          title: "Balance",
                          value:
                              " \$${_profileData!.coins.toStringAsFixed(2)} USD",
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _buildStatsCard(
                          icon: Icons.currency_exchange,
                          iconBg: const Color(0xffFFF0F3),
                          iconColor: const Color(0xffE11D48),
                          title: "Exchange Rate",
                          value:
                              "Buy: ${_profileData!.rate.buy} | Sell: ${_profileData!.rate.sell}",
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 22),

                // Account Section
                _sectionTitle("ACCOUNT"),
                _buildMenuContainer(
                  children: [
                    _buildMenuTile(
                      icon: Icons.person_outline,
                      title: "Personal Information",
                      onTap: _showEditProfileDialog,
                    ),
                    _divider(),
                    _buildMenuTile(
                      icon: Icons.currency_exchange,
                      title: "Money Request",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => RequestsScreen(),
                          ),
                        );
                      },
                    ),
                    _divider(),
                    _buildMenuTile(
                      icon: Icons.request_page,
                      title: "Load Funds",
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) => LoadFundsScreen(),
                          ),
                        );
                      },
                    ),
                  ],
                ),
                const SizedBox(height: 22),

                // Security Section
                _sectionTitle("SECURITY & SETTINGS"),
                _buildMenuContainer(
                  children: [
                    _buildMenuTile(
                      icon: Icons.lock_outline,
                      title: "Change Password",
                      onTap: _showChangePasswordDialog,
                    ),
                    _divider(),
                    _buildMenuTile(
                      icon: Icons.security,
                      title: "Security Pin",
                      onTap: () {
                        // Navigator.push(
                        //   context,
                        //   MaterialPageRoute(
                        //     builder: (context) => MpinManagementScreen(),
                        //   ),
                        // );
                      },
                    ),
                    _divider(),
                    _buildSwitchTile(
                      icon: Icons.notifications_none,
                      title: "Notifications",
                      value: notificationEnabled,
                      onChanged: _toggleNotifications,
                    ),
                    _divider(),
                    _buildBiometricSwitchTile(),
                  ],
                ),
                const SizedBox(height: 24),

                // Logout Button
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  child: Container(
                    width: double.infinity,
                    height: 52,
                    decoration: BoxDecoration(
                      color: const Color(0xffFFF1F2),
                      borderRadius: BorderRadius.circular(16),
                    ),
                    child: GestureDetector(
                      onTap: _showLogoutDialog,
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
      ),
    );
  }

  // ============ BUILD HELPERS ============

  Widget _buildBiometricSwitchTile() {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(
          _biometricType == "Face ID" ? Icons.face : Icons.fingerprint,
          color: const Color(0xff1F2937),
          size: 20,
        ),
      ),
      title: const Text(
        "Biometric Login",
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Color(0xff1F2937),
        ),
      ),
      subtitle: _isBiometricAvailable
          ? Text(
              "Use your $_biometricType to login",
              style: TextStyle(fontSize: 12, color: Color(0xff64748B)),
            )
          : Text(
              "Biometric not available",
              style: TextStyle(fontSize: 12, color: Colors.red),
            ),
      trailing: Switch(
        value: biometricEnabled && _isBiometricAvailable,
        onChanged: _isBiometricAvailable ? _toggleBiometric : null,
        activeColor: Colors.white,
        activeTrackColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _buildStatsCard({
    required IconData icon,
    required Color iconBg,
    required Color iconColor,
    required String title,
    required String value,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 10),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.03),
            blurRadius: 8,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(shape: BoxShape.circle, color: iconBg),
            child: Icon(icon, color: iconColor, size: 20),
          ),
          const SizedBox(height: 10),
          Text(
            title,
            style: const TextStyle(color: Color(0xff64748B), fontSize: 13),
          ),
          const SizedBox(height: 6),
          Text(
            value,
            style: const TextStyle(
              fontSize: 14,
              fontWeight: FontWeight.bold,
              color: Color(0xff1F2937),
            ),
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
          color: Colors.white,
          borderRadius: BorderRadius.circular(18),
        ),
        child: Column(children: children),
      ),
    );
  }

  Widget _buildMenuTile({
    required IconData icon,
    required String title,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: ListTile(
        dense: true,
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
        leading: Container(
          padding: const EdgeInsets.all(8),
          decoration: BoxDecoration(
            color: Theme.of(context).colorScheme.surfaceVariant,
            shape: BoxShape.circle,
          ),
          child: Icon(icon, color: const Color(0xff1F2937), size: 20),
        ),
        title: Text(
          title,
          style: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w500,
            color: Color(0xff1F2937),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: Color(0xff64748B),
          size: 20,
        ),
      ),
    );
  }

  Widget _buildSwitchTile({
    required IconData icon,
    required String title,
    required bool value,
    required Function(bool) onChanged,
  }) {
    return ListTile(
      dense: true,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
      leading: Container(
        padding: const EdgeInsets.all(8),
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceVariant,
          shape: BoxShape.circle,
        ),
        child: Icon(icon, color: const Color(0xff1F2937), size: 20),
      ),
      title: Text(
        title,
        style: TextStyle(
          fontSize: 15,
          fontWeight: FontWeight.w500,
          color: Color(0xff1F2937),
        ),
      ),
      trailing: Switch(
        value: value,
        onChanged: onChanged,
        activeColor: Colors.white,
        activeTrackColor: Theme.of(context).colorScheme.primary,
      ),
    );
  }

  Widget _divider() => const Divider(height: 1, color: Color(0xFFF6F6F6));

  Widget _sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(left: 20, bottom: 10),
      child: Align(
        alignment: Alignment.centerLeft,
        child: Text(
          title,
          style: const TextStyle(
            color: Color(0xff64748B),
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: 1,
          ),
        ),
      ),
    );
  }

  // ============ DIALOGS ============
  void _showEditProfileDialog() {
    _firstNameController.text = _profileData!.author.firstName;
    _middleNameController.text = _profileData!.author.middleName;
    _lastNameController.text = _profileData!.author.lastName;

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => StatefulBuilder(
        builder: (context, setDialogState) {
          return Dialog(
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(24),
            ),
            elevation: 0,
            backgroundColor: Colors.transparent,
            child: Container(
              width: MediaQuery.of(context).size.width * 0.9,
              constraints: BoxConstraints(
                maxHeight: MediaQuery.of(context).size.height * 0.9,
              ),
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
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    // Header
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(24),
                      decoration: BoxDecoration(
                        gradient: LinearGradient(
                          begin: Alignment.topLeft,
                          end: Alignment.bottomRight,
                          colors: [
                            Theme.of(context).colorScheme.primary,
                            Theme.of(context).colorScheme.primary,
                          ],
                        ),
                        borderRadius: BorderRadius.only(
                          topLeft: Radius.circular(24),
                          topRight: Radius.circular(24),
                        ),
                      ),
                      child: Column(
                        children: [
                          Align(
                            alignment: Alignment.topRight,
                            child: GestureDetector(
                              onTap: () => Navigator.pop(context),
                              child: Container(
                                padding: const EdgeInsets.all(8),
                                decoration: BoxDecoration(
                                  color: Colors.white.withOpacity(0.2),
                                  shape: BoxShape.circle,
                                ),
                                child: const Icon(
                                  Icons.close,
                                  color: Colors.white,
                                  size: 20,
                                ),
                              ),
                            ),
                          ),
                          const SizedBox(height: 8),
                          GestureDetector(
                            onTap: () =>
                                _showImagePickerDialog(context, setDialogState),
                            child: Stack(
                              children: [
                                Container(
                                  decoration: BoxDecoration(
                                    shape: BoxShape.circle,
                                    border: Border.all(
                                      color: Colors.white,
                                      width: 3,
                                    ),
                                    boxShadow: [
                                      BoxShadow(
                                        color: Colors.black.withOpacity(0.2),
                                        blurRadius: 10,
                                        offset: const Offset(0, 5),
                                      ),
                                    ],
                                  ),
                                  child: CircleAvatar(
                                    radius: 55,
                                    backgroundImage: _isUploadingImage
                                        ? null
                                        : (_selectedImage != null
                                                  ? FileImage(_selectedImage!)
                                                  : (_profileData!
                                                            .author
                                                            .image
                                                            .isNotEmpty
                                                        ? NetworkImage(
                                                            _profileData!
                                                                .author
                                                                .image,
                                                          )
                                                        : const NetworkImage(
                                                            'https://images.unsplash.com/photo-1500648767791-00dcc994a43e',
                                                          )))
                                              as ImageProvider,
                                    backgroundColor: Colors.grey[200],
                                    child: _isUploadingImage
                                        ? const CircularProgressIndicator(
                                            color: Colors.white,
                                          )
                                        : null,
                                  ),
                                ),
                                Positioned(
                                  right: 0,
                                  bottom: 0,
                                  child: Container(
                                    padding: const EdgeInsets.all(10),
                                    decoration: BoxDecoration(
                                      color: Colors.white,
                                      shape: BoxShape.circle,
                                      boxShadow: [
                                        BoxShadow(
                                          color: Colors.black.withOpacity(0.2),
                                          blurRadius: 5,
                                        ),
                                      ],
                                    ),
                                    child: Icon(
                                      Icons.camera_alt,
                                      color: Theme.of(
                                        context,
                                      ).colorScheme.primary,
                                      size: 20,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                          const Text(
                            'Edit Profile',
                            style: TextStyle(
                              fontSize: 24,
                              fontWeight: FontWeight.bold,
                              color: Colors.white,
                            ),
                          ),
                        ],
                      ),
                    ),
                    // Form Fields
                    Padding(
                      padding: const EdgeInsets.all(24),
                      child: Column(
                        children: [
                          _buildTextField(_firstNameController, 'First Name'),
                          const SizedBox(height: 16),
                          _buildTextField(_middleNameController, 'Middle Name'),
                          const SizedBox(height: 16),
                          _buildTextField(_lastNameController, 'Last Name'),
                          const SizedBox(height: 24),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton(
                                  onPressed: _isUpdating
                                      ? null
                                      : () => Navigator.pop(context),
                                  style: OutlinedButton.styleFrom(
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: Text('Cancel'),
                                ),
                              ),
                              SizedBox(width: 12),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: _isUpdating
                                      ? null
                                      : () => _updateProfile(context),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: Theme.of(
                                      context,
                                    ).colorScheme.primary,
                                    padding: const EdgeInsets.symmetric(
                                      vertical: 14,
                                    ),
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(16),
                                    ),
                                  ),
                                  child: _isUpdating
                                      ? const SizedBox(
                                          height: 20,
                                          width: 20,
                                          child: CircularProgressIndicator(
                                            strokeWidth: 2,
                                            valueColor:
                                                AlwaysStoppedAnimation<Color>(
                                                  Colors.white,
                                                ),
                                          ),
                                        )
                                      : const Text(
                                          'Save Changes',
                                          style: TextStyle(color: Colors.white),
                                        ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTextField(TextEditingController controller, String label) {
    return Container(
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: Theme.of(context).colorScheme.outlineVariant,
          width: 1,
        ),
      ),
      child: TextFormField(
        controller: controller,
        style: const TextStyle(fontSize: 16),
        decoration: InputDecoration(
          labelText: label,
          border: InputBorder.none,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 16,
          ),
        ),
      ),
    );
  }

  void _showImagePickerDialog(
    BuildContext context,
    StateSetter setDialogState,
  ) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (context) => Container(
        decoration: const BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.only(
            topLeft: Radius.circular(24),
            topRight: Radius.circular(24),
          ),
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 40,
              height: 4,
              margin: const EdgeInsets.symmetric(vertical: 12),
              decoration: BoxDecoration(
                color: Theme.of(context).colorScheme.outlineVariant,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.all(20),
              child: Text(
                'Change Profile Picture',
                style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xffE8F0FE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.photo_library,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: const Text('Choose from Gallery'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.gallery, setDialogState);
              },
            ),
            ListTile(
              leading: Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: Color(0xffE8F0FE),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.camera_alt,
                  color: Theme.of(context).colorScheme.primary,
                ),
              ),
              title: const Text('Take a Photo'),
              onTap: () {
                Navigator.pop(context);
                _pickImage(ImageSource.camera, setDialogState);
              },
            ),
            const SizedBox(height: 20),
          ],
        ),
      ),
    );
  }

  Future<void> _pickImage(
    ImageSource source,
    StateSetter setDialogState,
  ) async {
    try {
      final XFile? pickedFile = await _picker.pickImage(
        source: source,
        maxWidth: 1024,
        maxHeight: 1024,
        imageQuality: 85,
      );
      if (pickedFile != null) {
        setDialogState(() {
          _selectedImage = File(pickedFile.path);
          _isUploadingImage = true;
        });
        await _uploadImage(setDialogState);
      }
    } catch (e) {
      _showSnackBar('Error picking image: ${e.toString()}');
      setDialogState(() => _isUploadingImage = false);
    }
  }

  void _showChangePasswordDialog() {}
}
