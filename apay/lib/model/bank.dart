class BankListModel {
  final int id;
  final BankInfo bank;
  final String accountNumber;
  final String bankType;
  final String accountHolderName;
  final String branchName;
  final String branchCode;

  BankListModel({
    required this.id,
    required this.bank,
    required this.accountNumber,
    required this.bankType,
    required this.accountHolderName,
    required this.branchName,
    required this.branchCode,
  });

  factory BankListModel.fromJson(Map<String, dynamic> json) {
    return BankListModel(
      id: json['id'] ?? 0,
      bank: BankInfo.fromJson(json['bank'] ?? {}),
      accountNumber: json['account_number'] ?? '',
      bankType: json['bank_type'] ?? '',
      accountHolderName: json['account_holder_name'] ?? '',
      branchName: json['branch_name'] ?? '',
      branchCode: json['branch_code'] ?? '',
    );
  }
}

class BankInfo {
  final String logo;
  final String bankName;
  final String country;

  BankInfo({
    required this.logo,
    required this.bankName,
    required this.country,
  });

  factory BankInfo.fromJson(Map<String, dynamic> json) {
    return BankInfo(
      logo: json['logo'] ?? '',
      bankName: json['bank_name'] ?? '',
      country: json['country'] ?? '',
    );
  }
}