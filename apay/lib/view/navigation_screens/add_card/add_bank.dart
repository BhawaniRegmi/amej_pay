import 'package:apay/service/api_service.dart';
import 'package:flutter/material.dart';
import 'package:font_awesome_flutter/font_awesome_flutter.dart';

class AddBankAccountScreen extends StatefulWidget {
  final List<Map<String, dynamic>> availableBanks;

 AddBankAccountScreen({Key? key, required this.availableBanks})
    : super(key: key);

  @override
  State<AddBankAccountScreen> createState() => _AddBankAccountScreenState();
}

class _AddBankAccountScreenState extends State<AddBankAccountScreen> {
  final TextEditingController searchController = TextEditingController();
  final TextEditingController accountNumberController = TextEditingController();
  final TextEditingController accountHolderNameController =
      TextEditingController();
  final TextEditingController branchNameController = TextEditingController();
  final TextEditingController branchCodeController = TextEditingController();

  String searchQuery = '';
  int? selectedBankId;
  String selectedBankType = 'Primary';
  String? bankValidationError;

  final List<String> bankTypes = ['Primary', 'Secondary', 'Savings', 'Current'];
 Color get primaryBlue => Theme.of(context).colorScheme.primary;
 Color get darkBlue => Theme.of(context).colorScheme.primary;

  late ApiService _apiService;

  @override
  void initState() {
    super.initState();
    _apiService = ApiService();
  }

  @override
  void dispose() {
    searchController.dispose();
    accountNumberController.dispose();
    accountHolderNameController.dispose();
    branchNameController.dispose();
    branchCodeController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> get filteredBanks {
    // Hide list when a bank is already selected
    if (selectedBankId != null) return [];
    // Only show list when actively searching
    if (searchQuery.isEmpty) return [];

    return widget.availableBanks.where((bank) {
      final bankName = bank['bank_name']?.toLowerCase() ?? '';
      final country = bank['country']?.toLowerCase() ?? '';
      final query = searchQuery.toLowerCase();
      return bankName.contains(query) || country.contains(query);
    }).toList();
  }

  String getSelectedBankName() {
    final bank = widget.availableBanks.firstWhere(
      (bank) => bank['id'] == selectedBankId,
      orElse: () => {},
    );
    return bank.isNotEmpty
        ? bank['bank_name'] ?? 'Unknown Bank'
        : 'Unknown Bank';
  }

  Future<void> _addBankAccount() async {
    if (selectedBankId == null) {
      setState(() => bankValidationError = 'Please select a bank');
      return;
    }
    if (accountNumberController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter account number'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }
    if (accountHolderNameController.text.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter account holder name'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) =>
          Center(child: CircularProgressIndicator(color: primaryBlue)),
    );

    try {
      await _apiService.addBankAccount(
        bank: selectedBankId!,
        accountNumber: accountNumberController.text,
        bankType: selectedBankType,
        accountHolderName: accountHolderNameController.text,
        branchName: branchNameController.text,
        branchCode: branchCodeController.text,
      );
      Navigator.pop(context);
      Navigator.pop(context, true);
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Bank account added successfully!'),
          backgroundColor: Colors.green,
        ),
      );
    } catch (e) {
      Navigator.pop(context);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to add bank account: ${e.toString()}'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
 title: Text(
          'Add Bank Account',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.w700,
            color: Theme.of(context).textTheme.bodyMedium?.color,
          ),
        ),
        
        elevation: 0,
        leading: IconButton(
          icon: Icon(Icons.arrow_back, color: Theme.of(context).textTheme.bodyMedium?.color),
          onPressed: () => Navigator.pop(context),
        ),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
 child: Container(height: 1, color: Theme.of(context).colorScheme.outlineVariant),
        ),
      ),
      body: GestureDetector(
        // Dismiss dropdown when tapping outside
        onTap: () {
          if (selectedBankId == null) {
            setState(() {
              searchQuery = '';
              searchController.clear();
            });
          }
          FocusScope.of(context).unfocus();
        },
        child: SingleChildScrollView(
          child: Column(
            children: [
              // ── Select Bank Section ──────────────────────────────────
              Container(
 margin: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
 Padding(
                      padding: EdgeInsets.fromLTRB(22, 22, 22, 12),
                      child: Text(
                        'Select Bank',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                    ),
                    Padding(
 padding: EdgeInsets.fromLTRB(22, 0, 22, 22),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          // ── Search Field ─────────────────────────────
                          Container(
                            decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
                              borderRadius: BorderRadius.only(
                                topLeft: const Radius.circular(12),
                                topRight: const Radius.circular(12),
                                bottomLeft: Radius.circular(
                                  filteredBanks.isNotEmpty ? 0 : 12,
                                ),
                                bottomRight: Radius.circular(
                                  filteredBanks.isNotEmpty ? 0 : 12,
                                ),
                              ),
                              border: Border.all(
                                color: selectedBankId != null
                                    ? primaryBlue
                                    : filteredBanks.isNotEmpty
                                    ? primaryBlue.withOpacity(0.5)
 : Theme.of(context).colorScheme.outlineVariant,
                              ),
                            ),
                            child: TextField(
                              controller: searchController,
                              // Lock field after selection; user must tap ✕ to change
                              readOnly: selectedBankId != null,
                              decoration: InputDecoration(
                                hintText: selectedBankId != null
                                    ? 'Tap ✕ to change bank'
                                    : 'Search bank by name or country...',
                                hintStyle: TextStyle(
                                  color: selectedBankId != null
                                      ? primaryBlue.withOpacity(0.55)
                                      : const Color(0xff94A3B8),
                                  fontSize: 13,
                                ),
                                prefixIcon: Icon(
                                  selectedBankId != null
                                      ? Icons.account_balance
                                      : Icons.search,
                                  color: selectedBankId != null
                                      ? primaryBlue
                                      : const Color(0xff64748B),
                                  size: 20,
                                ),
                                suffixIcon: searchController.text.isNotEmpty
                                    ? IconButton(
                                        icon: const Icon(Icons.clear, size: 18),
                                        onPressed: () {
                                          setState(() {
                                            searchController.clear();
                                            searchQuery = '';
                                            selectedBankId = null;
                                            bankValidationError = null;
                                          });
                                        },
                                      )
                                    : null,
                                border: InputBorder.none,
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 14,
                                ),
                              ),
                              onChanged: (value) {
                                setState(() {
                                  searchQuery = value;
                                  selectedBankId = null;
                                  if (bankValidationError != null)
                                    bankValidationError = null;
                                });
                              },
                            ),
                          ),

                          // ── Dropdown Results ─────────────────────────
                          if (filteredBanks.isNotEmpty)
                            Container(
                              // Shows ~3.5 rows — signals more are scrollable
 constraints: BoxConstraints(maxHeight: 238),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                                border: Border(
                                  left: BorderSide(
                                    color: primaryBlue.withOpacity(0.5),
                                  ),
                                  right: BorderSide(
                                    color: primaryBlue.withOpacity(0.5),
                                  ),
                                  bottom: BorderSide(
                                    color: primaryBlue.withOpacity(0.5),
                                  ),
                                ),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.07),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  ),
                                ],
                              ),
                              child: ClipRRect(
 borderRadius: BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
                                child: ListView.builder(
                                  padding: EdgeInsets.zero,
                                  // Let the ConstrainedBox control height
                                  shrinkWrap: false,
                                  itemCount: filteredBanks.length,
                                  itemBuilder: (context, index) {
                                    final bank = filteredBanks[index];
                                    final isLast =
                                        index == filteredBanks.length - 1;
                                    return InkWell(
                                      onTap: () {
                                        setState(() {
                                          selectedBankId = bank['id'];
                                          searchController.text =
                                              bank['bank_name'];
                                          searchQuery = '';
                                          bankValidationError = null;
                                        });
                                        FocusScope.of(context).unfocus();
                                      },
                                      child: Container(
 padding: EdgeInsets.symmetric(
                                          horizontal: 16,
                                          vertical: 11,
                                        ),
                                        decoration: BoxDecoration(
                                          border: Border(
                                            bottom: BorderSide(
                                              color: isLast
                                                  ? Colors.transparent
 : Theme.of(context).colorScheme.surfaceVariant,
                                              width: 1,
                                            ),
                                          ),
                                        ),
                                        child: Row(
                                          children: [
                                            // Bank initial avatar
                                            Container(
                                              width: 40,
                                              height: 40,
                                              decoration: BoxDecoration(
                                                color: primaryBlue.withOpacity(
                                                  0.08,
                                                ),
                                                borderRadius:
                                                    BorderRadius.circular(10),
                                              ),
                                              child: Center(
                                                child: Text(
                                                  bank['bank_name']
                                                      .substring(0, 1)
                                                      .toUpperCase(),
                                                  style: TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.bold,
                                                    color: primaryBlue,
                                                  ),
                                                ),
                                              ),
                                            ),
 SizedBox(width: 12),
                                            Expanded(
                                              child: Column(
                                                crossAxisAlignment:
                                                    CrossAxisAlignment.start,
                                                children: [
                                                  Text(
                                                    bank['bank_name'],
 style: TextStyle(
                                                      fontSize: 14,
                                                      fontWeight:
                                                          FontWeight.w600,
                                                      color: Theme.of(context).textTheme.bodyMedium?.color,
                                                    ),
                                                  ),
                                                  const SizedBox(height: 2),
                                                  Row(
                                                    children: [
                                                      const Icon(
                                                        Icons.location_on,
                                                        size: 11,
                                                        color: Color(
                                                          0xff94A3B8,
                                                        ),
                                                      ),
                                                      const SizedBox(width: 3),
                                                      Text(
                                                        bank['country'],
                                                        style: const TextStyle(
                                                          fontSize: 12,
                                                          color: Color(
                                                            0xff94A3B8,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                ],
                                              ),
                                            ),
 Icon(
                                              Icons.chevron_right,
                                              size: 18,
                                              color: Theme.of(context).colorScheme.outline,
                                            ),
                                          ],
                                        ),
                                      ),
                                    );
                                  },
                                ),
                              ),
                            ),

                          // ── No Results ───────────────────────────────
                          if (filteredBanks.isEmpty &&
                              searchQuery.isNotEmpty &&
                              selectedBankId == null)
                            Container(
                              padding: const EdgeInsets.symmetric(vertical: 16),
                              decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
                                borderRadius: const BorderRadius.only(
                                  bottomLeft: Radius.circular(12),
                                  bottomRight: Radius.circular(12),
                                ),
 border: Border(
                                  left: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                                  right: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                                  bottom: BorderSide(color: Theme.of(context).colorScheme.outlineVariant),
                                ),
                              ),
                              child: const Center(
                                child: Text(
                                  'No banks found',
                                  style: TextStyle(
                                    color: Color(0xff94A3B8),
                                    fontSize: 13,
                                  ),
                                ),
                              ),
                            ),

                          // ── Validation Error ─────────────────────────
                          if (bankValidationError != null)
                            Padding(
                              padding: const EdgeInsets.only(top: 6, left: 4),
                              child: Text(
                                bankValidationError!,
                                style: const TextStyle(
                                  color: Colors.red,
                                  fontSize: 12,
                                ),
                              ),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),

              // ── Account Details Section ──────────────────────────────
              Container(
 margin: EdgeInsets.symmetric(horizontal: 16),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Padding(
 padding: EdgeInsets.all(22),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'Account Details',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.w700,
                          color: Theme.of(context).textTheme.bodyMedium?.color,
                        ),
                      ),
                      const SizedBox(height: 24),

                      _buildLabel('Account Number'),
                      const SizedBox(height: 8),
                      _buildInputField(
                        controller: accountNumberController,
                        hint: 'Enter account number',
                        icon: Icons.account_balance_wallet,
                        keyboardType: TextInputType.number,
                      ),
                      const SizedBox(height: 20),

                      _buildLabel('Account Holder Name'),
                      const SizedBox(height: 8),
                      _buildInputField(
                        controller: accountHolderNameController,
                        hint: 'Enter account holder name',
                        icon: Icons.person,
                      ),
 SizedBox(height: 20),

                      _buildLabel('Account Type'),
 SizedBox(height: 8),
                      Container(
                        decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
                          borderRadius: BorderRadius.circular(12),
 border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
                        ),
                        child: DropdownButtonHideUnderline(
                          child: DropdownButtonFormField<String>(
                            value: selectedBankType,
                            isExpanded: true,
                            decoration: const InputDecoration(
                              border: InputBorder.none,
                              contentPadding: EdgeInsets.symmetric(
                                horizontal: 16,
                                vertical: 12,
                              ),
                            ),
                            items: bankTypes.map((type) {
                              return DropdownMenuItem<String>(
                                value: type,
                                child: Row(
                                  children: [
                                    Icon(
                                      type == 'Primary'
                                          ? Icons.star
                                          : type == 'Secondary'
                                          ? Icons.star_border
                                          : type == 'Savings'
                                          ? Icons.savings
                                          : Icons.account_balance,
                                      size: 18,
                                      color: primaryBlue,
                                    ),
                                    const SizedBox(width: 10),
                                    Text(type),
                                  ],
                                ),
                              );
                            }).toList(),
                            onChanged: (value) =>
                                setState(() => selectedBankType = value!),
                          ),
                        ),
                      ),
                      const SizedBox(height: 20),

                      _buildLabel('Branch Name (Optional)'),
                      const SizedBox(height: 8),
                      _buildInputField(
                        controller: branchNameController,
                        hint: 'Enter branch name',
                        icon: Icons.location_city,
                      ),
                      const SizedBox(height: 20),

                      _buildLabel('Branch Code (Optional)'),
                      const SizedBox(height: 8),
                      _buildInputField(
                        controller: branchCodeController,
                        hint: 'Enter branch code',
                        icon: Icons.code,
                      ),
                    ],
                  ),
                ),
              ),

              const SizedBox(height: 24),

              // ── Add Button ───────────────────────────────────────────
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16),
                child: SizedBox(
                  width: double.infinity,
                  height: 56,
                  child: ElevatedButton(
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryBlue,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                      elevation: 2,
                    ),
                    onPressed: _addBankAccount,
                    child: const Text(
                      'Add Bank Account',
                      style: TextStyle(
                        fontSize: 17,
                        fontWeight: FontWeight.w600,
                        color: Colors.white,
                      ),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 28),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text) {
    return Text(
      text,
 style: TextStyle(
        fontWeight: FontWeight.w500,
        color: Theme.of(context).textTheme.bodySmall?.color,
        fontSize: 14,
      ),
    );
  }

  Widget _buildInputField({
    required TextEditingController controller,
    required String hint,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return Container(
      decoration: BoxDecoration(
 color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(12),
 border: Border.all(color: Theme.of(context).colorScheme.outlineVariant),
      ),
      child: TextFormField(
        controller: controller,
        keyboardType: keyboardType,
        decoration: InputDecoration(
          hintText: hint,
 hintStyle: TextStyle(color: Color(0xff94A3B8)),
          border: InputBorder.none,
 contentPadding: EdgeInsets.symmetric(
            horizontal: 16,
            vertical: 14,
          ),
          prefixIcon: Icon(icon, color: Theme.of(context).textTheme.bodySmall?.color, size: 20),
        ),
      ),
    );
  }
}
