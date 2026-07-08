import 'package:apay/service/api_service.dart';
import 'package:apay/view/home_screen.dart';
import 'package:apay/view/navigation_screens/add_card/add_bank.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';
import 'dart:convert';

class PaymentMethodsScreen extends StatefulWidget {
 PaymentMethodsScreen({super.key});

  @override
  State<PaymentMethodsScreen> createState() => _PaymentMethodsScreenState();
}

class _PaymentMethodsScreenState extends State<PaymentMethodsScreen> {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController cardController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController cvvController = TextEditingController();

  // Bank account controllers
  final TextEditingController selectedBankController = TextEditingController();
  final TextEditingController bankAccountController = TextEditingController();
  final TextEditingController bankHolderNameController =
      TextEditingController();
  final TextEditingController bankBranchNameController =
      TextEditingController();
  final TextEditingController bankBranchCodeController =
      TextEditingController();
  final TextEditingController deletePasswordController =
      TextEditingController();

  bool saveCard = true;
  String cardType = "";
  final _formKey = GlobalKey<FormState>();

  List<Map<String, dynamic>> savedCards = [];
  List<Map<String, dynamic>> savedBanks = [];
  int? selectedCardIndex;
  int? selectedBankId;

 Color get primaryBlue => Theme.of(context).colorScheme.primary;
 Color get darkBlue => Theme.of(context).colorScheme.primary;

  late ApiService _apiService;

  // Bank types
  final List<String> bankTypes = ['Primary', 'Secondary', 'Savings', 'Current'];
  String selectedBankType = 'Primary';
  int? selectedBankIdForAdd;

  // Available banks list
  List<Map<String, dynamic>> availableBanks = [];

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
    _loadSavedCards();
    _addDummyCards();
    _fetchBanks();
    _fetchBankAccounts();
  }

  // Fetch available banks
  Future<void> _fetchBanks() async {
    try {
      final response = await _apiService.getBanks();
      setState(() {
        availableBanks = List<Map<String, dynamic>>.from(response);
      });
    } catch (e) {
      print('Error fetching banks: $e');
    }
  }

  // Update _fetchBankAccounts to properly handle the response structure
  Future<void> _fetchBankAccounts() async {
    try {
      // Assuming your API endpoint for fetching user's bank accounts
      final response = await _apiService
          .getUserBankAccounts(); // You'll need to implement this
      setState(() {
        savedBanks = List<Map<String, dynamic>>.from(response);
      });
      await _saveBanksToPrefs();
    } catch (e) {
      print('Error fetching bank accounts: $e');
    }
  }

  void _showAddBankDialog() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) =>
            AddBankAccountScreen(availableBanks: availableBanks),
      ),
    ).then((result) {
      if (result == true) {
        _fetchBankAccounts(); // Refresh the bank accounts list
      }
    });
  }

  // Add dummy cards for testing
  void _addDummyCards() async {
    if (savedCards.isEmpty) {
      List<Map<String, dynamic>> dummyCards = [
        {
          'id': 'dummy1',
          'cardholderName': 'John Doe',
          'cardNumber': '**** **** **** 4289',
          'fullCardNumber': '4111111111114289',
          'expiryDate': '12/28',
          'cvv': '123',
          'cardType': 'VISA',
          'isPrimary': true,
          'dateAdded': DateTime.now().toIso8601String(),
        },
        {
          'id': 'dummy2',
          'cardholderName': 'Jane Smith',
          'cardNumber': '**** **** **** 5555',
          'fullCardNumber': '5555555555554444',
          'expiryDate': '08/25',
          'cvv': '456',
          'cardType': 'MASTERCARD',
          'isPrimary': false,
          'dateAdded': DateTime.now().toIso8601String(),
        },
      ];

      setState(() {
        savedCards = dummyCards;
      });
      await _saveCardsToPrefs();
    }
  }

  // Load saved cards from SharedPreferences
  Future<void> _loadSavedCards() async {
    final prefs = await SharedPreferences.getInstance();
    String? cardsJson = prefs.getString('saved_cards');
    if (cardsJson != null) {
      List<dynamic> decodedList = json.decode(cardsJson);
      setState(() {
        savedCards = decodedList
            .map((item) => Map<String, dynamic>.from(item))
            .toList();
      });
    }
  }

  // Save cards to SharedPreferences
  Future<void> _saveCardsToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    String cardsJson = json.encode(savedCards);
    await prefs.setString('saved_cards', cardsJson);
  }

  // Save banks to SharedPreferences
  Future<void> _saveBanksToPrefs() async {
    final prefs = await SharedPreferences.getInstance();
    String banksJson = json.encode(savedBanks);
    await prefs.setString('saved_banks', banksJson);
  }

  // Helper method to get bank name by ID
  String _getBankNameById(int bankId) {
    final bank = availableBanks.firstWhere(
      (bank) => bank['id'] == bankId,
      orElse: () => {},
    );
    return bank.isNotEmpty
        ? bank['bank_name'] ?? 'Unknown Bank'
        : 'Unknown Bank';
  }

  // Add new bank account
  Future<void> _addBankAccount() async {
    if (selectedBankIdForAdd == null) {
      _showSnackBar('Please select a bank');
      return;
    }

    if (bankAccountController.text.isEmpty) {
      _showSnackBar('Please enter account number');
      return;
    }
    if (bankHolderNameController.text.isEmpty) {
      _showSnackBar('Please enter account holder name');
      return;
    }

    // Show loading indicator
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => const Center(child: CircularProgressIndicator()),
    );

    try {
      final response = await _apiService.addBankAccount(
        bank: selectedBankIdForAdd!,
        accountNumber: bankAccountController.text,
        bankType: selectedBankType,
        accountHolderName: bankHolderNameController.text,
        branchName: bankBranchNameController.text,
        branchCode: bankBranchCodeController.text,
      );

      // Close loading dialog
      Navigator.pop(context);
      // Close add bank dialog
      Navigator.pop(context);

      _showSnackBar('Bank account added successfully!', isError: false);
      await _fetchBankAccounts(); // Refresh the list

      // Clear form
      bankAccountController.clear();
      bankHolderNameController.clear();
      bankBranchNameController.clear();
      bankBranchCodeController.clear();
      setState(() {
        selectedBankIdForAdd = null;
        selectedBankType = 'Primary';
      });
    } catch (e) {
      // Close loading dialog
      Navigator.pop(context);
      _showSnackBar('Failed to add bank account: ${e.toString()}');
    }
  }

  // Delete bank account
  Future<void> _deleteBankAccount(int bankId) async {
    if (deletePasswordController.text.isEmpty) {
      _showSnackBar('Please enter your password');
      return;
    }

    try {
      final response = await _apiService.deleteBankAccount(
        bankId,
        deletePasswordController.text,
      );
      _showSnackBar(
        response['message'] ?? 'Bank account deleted successfully!',
        isError: false,
      );
      Navigator.pop(context); // Close delete dialog
      _fetchBankAccounts(); // Refresh the list
      deletePasswordController.clear();
    } catch (e) {
      _showSnackBar('Failed to delete bank account: ${e.toString()}');
    }
  }

  // Add new card
  void _addCard() {
    if (_formKey.currentState!.validate()) {
      String cleanedCardNumber = cardController.text.replaceAll(
        RegExp(r'\s+'),
        '',
      );
      bool cardExists = savedCards.any(
        (card) => card['fullCardNumber'] == cleanedCardNumber,
      );

      if (cardExists) {
        _showSnackBar("This card has already been added!", isError: true);
        return;
      }

      Map<String, dynamic> newCard = {
        'id': DateTime.now().millisecondsSinceEpoch.toString(),
        'cardholderName': nameController.text,
        'cardNumber': _maskCardNumber(cardController.text),
        'fullCardNumber': cleanedCardNumber,
        'expiryDate': expiryController.text,
        'cvv': cvvController.text,
        'cardType': cardType,
        'isPrimary': savedCards.isEmpty,
        'dateAdded': DateTime.now().toIso8601String(),
      };

      setState(() {
        if (savedCards.isEmpty) {
          newCard['isPrimary'] = true;
        }
        savedCards.add(newCard);
      });

      _saveCardsToPrefs();
      _clearCardForm();
      _showSnackBar("Card added successfully!", isError: false);
    }
  }

  void _clearCardForm() {
    nameController.clear();
    cardController.clear();
    expiryController.clear();
    cvvController.clear();
    setState(() {
      cardType = "";
    });
  }

  String _maskCardNumber(String cardNumber) {
    String cleaned = cardNumber.replaceAll(RegExp(r'\s+'), '');
    if (cleaned.length <= 4) return cleaned;
    String last4 = cleaned.substring(cleaned.length - 4);
    return "**** **** **** $last4";
  }

  void _setPrimaryCard(int index) {
    setState(() {
      for (int i = 0; i < savedCards.length; i++) {
        savedCards[i]['isPrimary'] = (i == index);
      }
    });
    _saveCardsToPrefs();
    _showSnackBar("Primary card updated!", isError: false);
  }

  void _deleteCard(int index) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text("Delete Card"),
        content: const Text("Are you sure you want to delete this card?"),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text("Cancel", style: TextStyle(color: Colors.grey)),
          ),
          TextButton(
            onPressed: () {
              setState(() {
                savedCards.removeAt(index);
                if (savedCards.isNotEmpty &&
                    !savedCards.any((card) => card['isPrimary'] == true)) {
                  savedCards[0]['isPrimary'] = true;
                }
              });
              _saveCardsToPrefs();
              Navigator.pop(context);
              _showSnackBar("Card deleted successfully!", isError: false);
            },
            child: const Text("Delete", style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void _showDeleteBankDialog(int bankId) {
    deletePasswordController.clear();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete Bank Account'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Are you sure you want to delete this bank account?'),
            const SizedBox(height: 16),
            TextField(
              controller: deletePasswordController,
              decoration: const InputDecoration(
                labelText: 'Enter Password',
                border: OutlineInputBorder(),
                prefixIcon: Icon(Icons.lock),
              ),
              obscureText: true,
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => _deleteBankAccount(bankId),
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: const Text('Delete'),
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
        duration: const Duration(seconds: 2),
      ),
    );
  }

  String detectCardType(String cardNumber) {
    String cleanedNumber = cardNumber.replaceAll(RegExp(r'\s+'), '');
    if (cleanedNumber.isEmpty) return "";
    if (cleanedNumber.startsWith('4')) return "VISA";
    if (cleanedNumber.startsWith(RegExp(r'5[1-5]'))) return "MASTERCARD";
    if (cleanedNumber.startsWith('34') || cleanedNumber.startsWith('37'))
      return "AMEX";
    if (cleanedNumber.startsWith('6011') || cleanedNumber.startsWith('65'))
      return "DISCOVER";
    return "CARD";
  }

  String formatCardNumber(String value) {
    String cleaned = value.replaceAll(RegExp(r'\s+'), '');
    String formatted = '';
    for (int i = 0; i < cleaned.length; i++) {
      if (i > 0 && i % 4 == 0) formatted += ' ';
      formatted += cleaned[i];
    }
    return formatted;
  }

  String? validateName(String? value) {
    if (value == null || value.isEmpty) return "Cardholder name is required";
    if (value.length < 3) return "Name must be at least 3 characters";
    return null;
  }

  String? validateCardNumber(String? value) {
    if (value == null || value.isEmpty) return "Card number is required";
    String cleanedNumber = value.replaceAll(RegExp(r'\s+'), '');
    if (cleanedNumber.length < 12 || cleanedNumber.length > 16)
      return "Card number must be between 12-16 digits";
    return null;
  }

  String? validateExpiryDate(String? value) {
    if (value == null || value.isEmpty) return "Expiry date is required";
    if (!RegExp(r'^(0[1-9]|1[0-2])\/([0-9]{2})$').hasMatch(value))
      return "Invalid format. Use MM/YY";
    return null;
  }

  String? validateCVV(String? value) {
    if (value == null || value.isEmpty) return "CVV is required";
    return null;
  }

  Future<void> _selectMonthYear(BuildContext context) async {
    int selectedMonth = DateTime.now().month;
    int selectedYear = DateTime.now().year;
    await showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, setStateDialog) {
            return AlertDialog(
              title: const Text(
                'Select Expiry Date',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
              content: SizedBox(
                height: 250,
                width: 300,
                child: Column(
                  children: [
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'Month',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ListView.builder(
                              itemCount: 12,
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                int month = index + 1;
                                bool isSelected = selectedMonth == month;
                                return GestureDetector(
                                  onTap: () => setStateDialog(
                                    () => selectedMonth = month,
                                  ),
                                  child: Container(
                                    width: 70,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? primaryBlue
                                          : Theme.of(context).colorScheme.surfaceVariant,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryBlue
                                            : Theme.of(context).colorScheme.outlineVariant,
                                      ),
                                    ),
                                    child: Column(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Text(
                                          DateFormat(
                                            'MMM',
                                          ).format(DateTime(2024, month)),
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white
                                                : Colors.black87,
                                            fontWeight: FontWeight.bold,
                                          ),
                                        ),
                                        const SizedBox(height: 4),
                                        Text(
                                          month.toString().padLeft(2, '0'),
                                          style: TextStyle(
                                            color: isSelected
                                                ? Colors.white70
                                                : Colors.grey,
                                            fontSize: 12,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(height: 16),
                    Expanded(
                      child: Column(
                        children: [
                          const Text(
                            'Year',
                            style: TextStyle(
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                          const SizedBox(height: 8),
                          Expanded(
                            child: ListView.builder(
                              itemCount: 20,
                              scrollDirection: Axis.horizontal,
                              itemBuilder: (context, index) {
                                int year = DateTime.now().year + index;
                                bool isSelected = selectedYear == year;
                                return GestureDetector(
                                  onTap: () =>
                                      setStateDialog(() => selectedYear = year),
                                  child: Container(
                                    width: 80,
                                    margin: const EdgeInsets.symmetric(
                                      horizontal: 4,
                                    ),
                                    decoration: BoxDecoration(
                                      color: isSelected
                                          ? primaryBlue
                                          : Theme.of(context).colorScheme.surfaceVariant,
                                      borderRadius: BorderRadius.circular(12),
                                      border: Border.all(
                                        color: isSelected
                                            ? primaryBlue
                                            : Theme.of(context).colorScheme.outlineVariant,
                                      ),
                                    ),
                                    child: Center(
                                      child: Text(
                                        year.toString(),
                                        style: TextStyle(
                                          color: isSelected
                                              ? Colors.white
                                              : Colors.black87,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),
                                );
                              },
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(backgroundColor: primaryBlue),
                  onPressed: () {
                    String formattedDate =
                        "${selectedMonth.toString().padLeft(2, '0')}/${selectedYear.toString().substring(2)}";
                    setState(() => expiryController.text = formattedDate);
                    Navigator.pop(context);
                  },
                  child: const Text(
                    'OK',
                    style: TextStyle(color: Colors.white),
                  ),
                ),
              ],
            );
          },
        );
      },
    );
  }

  void _showCardOptions(int index) {
    Map<String, dynamic> card = savedCards[index];
    showModalBottomSheet(
      context: context,
      
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 30),
              if (!card['isPrimary'])
                _bottomSheetTile(
                  icon: FontAwesomeIcons.star,
                  title: "Set as Primary",
                  subtitle: "Make this your default payment method",
                  color: primaryBlue,
                  onTap: () {
                    Navigator.pop(context);
                    _setPrimaryCard(index);
                  },
                ),
              if (!card['isPrimary']) const SizedBox(height: 22),
              _bottomSheetTile(
                icon: FontAwesomeIcons.trash,
                title: "Remove Card",
                subtitle: "Delete this payment method",
                color: const Color(0xffE11D48),
                onTap: () {
                  Navigator.pop(context);
                  _deleteCard(index);
                },
              ),
              const SizedBox(height: 25),
            ],
          ),
        );
      },
    );
  }

  void _showBankOptions(Map<String, dynamic> bank) {
    showModalBottomSheet(
      context: context,
      
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
      ),
      builder: (context) {
        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 50,
                height: 5,
                decoration: BoxDecoration(
                  color: Theme.of(context).colorScheme.outlineVariant,
                  borderRadius: BorderRadius.circular(20),
                ),
              ),
              const SizedBox(height: 30),
              _bottomSheetTile(
                icon: FontAwesomeIcons.trash,
                title: "Remove Bank Account",
                subtitle: "Delete this bank account",
                color: const Color(0xffE11D48),
                onTap: () {
                  Navigator.pop(context);
                  _showDeleteBankDialog(bank['id']);
                },
              ),
              const SizedBox(height: 25),
            ],
          ),
        );
      },
    );
  }

  Widget _bottomSheetTile({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required VoidCallback onTap,
  }) {
    return InkWell(
      onTap: onTap,
      child: Row(
        children: [
          Container(
            width: 46,
            height: 46,
            decoration: BoxDecoration(
              color: color.withOpacity(0.1),
              shape: BoxShape.circle,
            ),
            child: Icon(icon, color: color, size: 22),
          ),
          const SizedBox(width: 16),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: color,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  subtitle,
                  style: TextStyle(fontSize: 13, color: Colors.grey.shade500),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _getCardIcon(String type) {
    IconData icon;
    switch (type) {
      case "VISA":
        icon = FontAwesomeIcons.ccVisa;
        break;
      case "MASTERCARD":
        icon = FontAwesomeIcons.ccMastercard;
        break;
      case "AMEX":
        icon = FontAwesomeIcons.ccAmex;
        break;
      case "DISCOVER":
        icon = FontAwesomeIcons.ccDiscover;
        break;
      default:
        icon = FontAwesomeIcons.creditCard;
    }
    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: Colors.white.withOpacity(0.2),
        borderRadius: BorderRadius.circular(12),
      ),
      child: FaIcon(icon, color: Colors.white, size: 36),
    );
  }

  Widget _getSavedCardIcon(String type) {
    IconData icon;
    Color color;
    switch (type) {
      case "VISA":
        icon = FontAwesomeIcons.ccVisa;
        color = primaryBlue;
        break;
      case "MASTERCARD":
        icon = FontAwesomeIcons.ccMastercard;
 color = Color(0xffE11D48);
        break;
      case "AMEX":
        icon = FontAwesomeIcons.ccAmex;
        color = primaryBlue;
        break;
      case "DISCOVER":
        icon = FontAwesomeIcons.ccDiscover;
        color = primaryBlue;
        break;
      default:
        icon = FontAwesomeIcons.creditCard;
        color = Colors.grey;
    }
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(child: FaIcon(icon, color: color, size: 28)),
    );
  }

  Widget _getBankIcon(String bankName) {
    return Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surfaceVariant,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Center(
        child: Text(
          bankName.substring(0, 1).toUpperCase(),
 style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: Theme.of(context).colorScheme.primary,
          ),
        ),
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

  InputDecoration _buildInputDecoration(
    String hint,
    IconData icon, {
    Widget? suffix,
  }) {
    return InputDecoration(
      hintText: hint,
 hintStyle: TextStyle(color: Color(0xff94A3B8), fontSize: 14),
      prefixIcon: Icon(icon, color: Theme.of(context).textTheme.bodySmall?.color, size: 20),
      suffixIcon: suffix,
      filled: true,
 fillColor: Theme.of(context).colorScheme.surface,
 contentPadding: EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
        borderSide: BorderSide.none,
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(16),
 borderSide: BorderSide(color: Theme.of(context).colorScheme.primary, width: 1.5),
      ),
    );
  }

  Widget _savedCardTile({
    required String cardType,
    required String cardNumber,
    required String expiry,
    required bool isPrimary,
    required VoidCallback onTap,
  }) {
    return Padding(
 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          if (isPrimary)
            Container(
              width: 4,
              height: 50,
              margin: const EdgeInsets.only(right: 14),
              decoration: BoxDecoration(
                color: primaryBlue,
                borderRadius: BorderRadius.circular(20),
              ),
            ),
          _getSavedCardIcon(cardType),
 SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Text(
                      cardType,
 style: TextStyle(
                        fontSize: 15,
                        fontWeight: FontWeight.w600,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
 SizedBox(width: 8),
                    Text(
                      cardNumber,
 style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
 SizedBox(height: 6),
                Row(
                  children: [
                    if (isPrimary)
                      Container(
 padding: EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: primaryBlue.withOpacity(0.1),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          "Primary",
                          style: TextStyle(
                            color: Theme.of(context).colorScheme.primary,
                            fontWeight: FontWeight.w600,
                            fontSize: 11,
                          ),
                        ),
                      ),
 if (isPrimary) SizedBox(width: 12),
                    Text(
                      "Exp: $expiry",
 style: TextStyle(
                        color: Theme.of(context).textTheme.bodySmall?.color,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
          InkWell(
            onTap: onTap,
            child: Icon(
              Icons.more_vert,
              color: Theme.of(context).textTheme.bodySmall?.color,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _savedBankTile(Map<String, dynamic> bank, int index) {
    // Handle different possible data structures
    String bankName = '';
    if (bank['bank_name'] != null) {
      bankName = bank['bank_name'];
    } else if (bank['bank'] != null && bank['bank']['bank_name'] != null) {
      bankName = bank['bank']['bank_name'];
    } else {
      bankName = 'Unknown Bank';
    }

    String accountNumber = bank['account_number']?.toString() ?? '';
    String maskedNumber = accountNumber.length >= 4
        ? '****${accountNumber.substring(accountNumber.length - 4)}'
        : '****';

    return Padding(
 padding: EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Row(
        children: [
          _getBankIcon(bankName),
 SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  bankName,
 style: TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: Theme.of(context).textTheme.bodyMedium?.color,
                  ),
                ),
 SizedBox(height: 4),
                Text(
                  maskedNumber,
 style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 13,
                  ),
                ),
 SizedBox(height: 4),
                Text(
                  "${bank['account_holder_name'] ?? ''} • ${bank['bank_type'] ?? ''}",
 style: TextStyle(
                    color: Theme.of(context).textTheme.bodySmall?.color,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          InkWell(
            onTap: () => _showBankOptions(bank),
            child: Icon(
              Icons.more_vert,
              color: Theme.of(context).textTheme.bodySmall?.color,
              size: 20,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuContainer({required List<Widget> children}) {
    return Container(
      margin: const EdgeInsets.symmetric(horizontal: 16),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(children: children),
    );
  }

  Widget _sectionTitle(String title) {
    return Padding(
 padding: EdgeInsets.only(left: 20, bottom: 10, top: 4),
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

  @override
  Widget build(BuildContext context) {
    return WillPopScope(
      onWillPop: _onWillPop,
      child: Scaffold(
        backgroundColor: Theme.of(context).scaffoldBackgroundColor,
        body: SafeArea(
          child: Column(
            children: [
              Container(
                color: Colors.white,
 padding: EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 12,
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    IconButton(
 icon: Icon(
                        Icons.arrow_back,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                        size: 22,
                      ),
                      onPressed: () => Navigator.pushReplacement(
                        context,
                        MaterialPageRoute(
 builder: (context) => HomeScreen(),
                        ),
                      ),
                    ),
                    Text(
                      "Payment Methods",
                      style: TextStyle(
                        fontSize: 20,
                        fontWeight: FontWeight.w700,
                        color: Theme.of(context).textTheme.bodyMedium?.color,
                      ),
                    ),
                    const SizedBox(width: 48),
                  ],
                ),
              ),
 Divider(height: 1),
              Expanded(
                child: SingleChildScrollView(
 padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Live Card Preview
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          borderRadius: BorderRadius.circular(16),
                          gradient: LinearGradient(
                            colors: [primaryBlue, darkBlue],
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: primaryBlue.withOpacity(0.25),
                              blurRadius: 12,
                              offset: const Offset(0, 6),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                _getCardIcon(cardType),
                                const FaIcon(
                                  FontAwesomeIcons.wifi,
                                  color: Colors.white70,
                                  size: 20,
                                ),
                              ],
                            ),
                            const SizedBox(height: 20),
                            const Text(
                              "CARD NUMBER",
                              style: TextStyle(
                                color: Colors.white70,
                                fontSize: 9,
                              ),
                            ),
                            const SizedBox(height: 4),
                            Text(
                              cardController.text.isEmpty
                                  ? "**** **** **** ****"
                                  : formatCardNumber(cardController.text),
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 14,
                                letterSpacing: 1.5,
                              ),
                            ),
                            const SizedBox(height: 16),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "CARD HOLDER",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 8,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    SizedBox(
                                      width: 100,
                                      child: Text(
                                        nameController.text.isEmpty
                                            ? "YOUR NAME"
                                            : nameController.text.toUpperCase(),
                                        style: const TextStyle(
                                          color: Colors.white,
                                          fontSize: 10,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                  ],
                                ),
                                Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Text(
                                      "EXPIRES",
                                      style: TextStyle(
                                        color: Colors.white70,
                                        fontSize: 8,
                                      ),
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      expiryController.text.isEmpty
                                          ? "MM/YY"
                                          : expiryController.text,
                                      style: const TextStyle(
                                        color: Colors.white,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
 SizedBox(height: 22),
                      // Add Card Form
                      Container(
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(18),
                        ),
                        child: Form(
                          key: _formKey,
                          child: Padding(
 padding: EdgeInsets.all(22),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  children: [
                                    Container(
 padding: EdgeInsets.all(8),
 decoration: BoxDecoration(
                                        color: Theme.of(context).colorScheme.surfaceVariant,
                                        shape: BoxShape.circle,
                                      ),
                                      child: FaIcon(
                                        FontAwesomeIcons.plus,
                                        color: Theme.of(context).colorScheme.primary,
                                        size: 20,
                                      ),
                                    ),
                                    const SizedBox(width: 12),
                                    const Text(
                                      "Add New Card",
                                      style: TextStyle(
                                        fontSize: 20,
                                        fontWeight: FontWeight.w700,
                                      ),
                                    ),
                                  ],
                                ),
 SizedBox(height: 28),
                                Text(
                                  "Cardholder Name",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context).textTheme.bodySmall?.color,
                                    fontSize: 14,
                                  ),
                                ),
 SizedBox(height: 10),
                                TextFormField(
                                  controller: nameController,
                                  validator: validateName,
                                  onChanged: (value) => setState(() {}),
                                  decoration: _buildInputDecoration(
                                    "Enter cardholder's name",
                                    FontAwesomeIcons.user,
                                  ),
                                ),
 SizedBox(height: 22),
                                Text(
                                  "Card Number",
                                  style: TextStyle(
                                    fontWeight: FontWeight.w500,
                                    color: Theme.of(context).textTheme.bodySmall?.color,
                                    fontSize: 14,
                                  ),
                                ),
 SizedBox(height: 10),
                                TextFormField(
                                  controller: cardController,
                                  validator: validateCardNumber,
                                  maxLength: 19,
                                  onChanged: (value) {
                                    setState(() {
                                      String cleaned = value.replaceAll(
                                        RegExp(r'\s+'),
                                        '',
                                      );
                                      if (cleaned.length <= 16) {
                                        cardType = detectCardType(cleaned);
                                        String formatted = formatCardNumber(
                                          value,
                                        );
                                        if (formatted != value &&
                                            cleaned.length <= 16) {
                                          cardController
                                              .value = TextEditingValue(
                                            text: formatted,
                                            selection: TextSelection.collapsed(
                                              offset: formatted.length,
                                            ),
                                          );
                                        }
                                      }
                                    });
                                  },
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(16),
                                  ],
                                  decoration: _buildInputDecoration(
                                    "Enter card number",
                                    FontAwesomeIcons.creditCard,
                                    suffix: cardType.isNotEmpty
                                        ? Padding(
                                            padding: const EdgeInsets.only(
                                              right: 12,
                                            ),
                                            child: _getSavedCardIcon(cardType),
                                          )
                                        : null,
                                  ),
                                ),
                                Row(
                                  children: [
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "Expiry Date",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: Theme.of(context).textTheme.bodySmall?.color,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          GestureDetector(
                                            onTap: () =>
                                                _selectMonthYear(context),
                                            child: AbsorbPointer(
                                              child: TextFormField(
                                                controller: expiryController,
                                                validator: validateExpiryDate,
                                                decoration:
                                                    _buildInputDecoration(
                                                      "MM/YY",
                                                      FontAwesomeIcons.calendar,
                                                    ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
 SizedBox(width: 16),
                                    Expanded(
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: [
                                          Text(
                                            "CVV",
                                            style: TextStyle(
                                              fontWeight: FontWeight.w500,
                                              color: Theme.of(context).textTheme.bodySmall?.color,
                                              fontSize: 14,
                                            ),
                                          ),
                                          const SizedBox(height: 10),
                                          TextFormField(
                                            controller: cvvController,
                                            validator: validateCVV,
                                            obscureText: true,
                                            keyboardType: TextInputType.number,
                                            maxLength: 4,
                                            decoration: _buildInputDecoration(
                                              "***",
                                              FontAwesomeIcons.lock,
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
 SizedBox(height: 18),
                                Row(
                                  children: [
                                    SizedBox(
                                      width: 24,
                                      height: 24,
                                      child: Checkbox(
                                        value: saveCard,
                                        activeColor: primaryBlue,
                                        onChanged: (value) =>
                                            setState(() => saveCard = value!),
                                      ),
                                    ),
 SizedBox(width: 12),
 Expanded(
                                      child: Text(
                                        "Save card securely for future payments",
                                        style: TextStyle(
                                          fontSize: 14,
                                          color: Theme.of(context).textTheme.bodySmall?.color,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 20),
                                SizedBox(
                                  width: double.infinity,
                                  height: 52,
                                  child: ElevatedButton(
                                    style: ElevatedButton.styleFrom(
                                      backgroundColor: primaryBlue,
                                      shape: RoundedRectangleBorder(
                                        borderRadius: BorderRadius.circular(16),
                                      ),
                                    ),
                                    onPressed: _addCard,
                                    child: const Text(
                                      "Add Card",
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.w600,
                                        color: Colors.white,
                                      ),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 22),
                      // Bank Accounts Section
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          _sectionTitle("BANK ACCOUNTS"),
                          TextButton.icon(
                            onPressed: _showAddBankDialog,
                            icon: Icon(Icons.add, size: 18, color: primaryBlue),
                            label: Text(
                              "Add Bank",
                              style: TextStyle(
                                color: primaryBlue,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ),
                        ],
                      ),
                      if (savedBanks.isEmpty)
                        Container(
                          margin: const EdgeInsets.symmetric(horizontal: 16),
                          padding: const EdgeInsets.all(32),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: Column(
                            children: [
                              const Icon(
                                Icons.account_balance,
                                size: 48,
                                color: Colors.grey,
                              ),
                              const SizedBox(height: 12),
                              const Text(
                                "No bank accounts added",
                                style: TextStyle(color: Colors.grey),
                              ),
                              const SizedBox(height: 8),
                              TextButton(
                                onPressed: _showAddBankDialog,
                                child: const Text("Add Bank Account"),
                              ),
                            ],
                          ),
                        )
                      else
                        ...savedBanks.asMap().entries.map((entry) {
                          return Column(
                            children: [
                              _buildMenuContainer(
                                children: [
                                  _savedBankTile(entry.value, entry.key),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        }),
                      const SizedBox(height: 22),
                      // Saved Cards Section
                      if (savedCards.isNotEmpty) ...[
                        _sectionTitle("SAVED CARDS"),
                        ...savedCards.asMap().entries.map((entry) {
                          int index = entry.key;
                          Map<String, dynamic> card = entry.value;
                          return Column(
                            children: [
                              _buildMenuContainer(
                                children: [
                                  _savedCardTile(
                                    cardType: card['cardType'],
                                    cardNumber: card['cardNumber'],
                                    expiry: card['expiryDate'],
                                    isPrimary: card['isPrimary'],
                                    onTap: () => _showCardOptions(index),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 12),
                            ],
                          );
                        }),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
