class DashboardModel {
  final Wallet wallet;
  final List<RecentActivity> recentActivity;

  DashboardModel({
    required this.wallet,
    required this.recentActivity,
  });

  factory DashboardModel.fromJson(Map<String, dynamic> json) {
    return DashboardModel(
      wallet: Wallet.fromJson(json['wallet']),
      recentActivity: (json['recent_activity'] as List)
          .map((item) => RecentActivity.fromJson(item))
          .toList(),
    );
  }
}

class Wallet {
  final String walletId;
  final double balance;
  final String currency;

  Wallet({required this.walletId, required this.balance, required this.currency});

  factory Wallet.fromJson(Map<String, dynamic> json) {
    return Wallet(
      walletId: json['wallet_id'],
      balance: json['balance'].toDouble(),
      currency: json['currency'],
    );
  }
}

class RecentActivity {
  final String id;
  final double amount;
  final To to;
  final String remarks;
  final DateTime date;
  final Author author;
  final String title;
  final bool status;
  final String direction;

  RecentActivity({
    required this.id,
    required this.amount,
    required this.to,
    required this.remarks,
    required this.date,
    required this.author,
    required this.title,
    required this.status,
    required this.direction,
  });

  factory RecentActivity.fromJson(Map<String, dynamic> json) {
    return RecentActivity(
      id: json['id'],
      amount: json['amount'].toDouble(),
      to: To.fromJson(json['to']),
      remarks: json['remarks'],
      date: DateTime.parse(json['date']),
      author: Author.fromJson(json['author']),
      title: json['title'],
      status: json['status'],
      direction: json['direction'],
    );
  }
}

class To {
  final int id;
  final String fullName;
  final String email;
  final String image;

  To({required this.id, required this.fullName, required this.email, required this.image});

  factory To.fromJson(Map<String, dynamic> json) {
    return To(
      id: json['id'],
      fullName: json['full_name'],
      email: json['email'],
      image: json['image'] ?? '',
    );
  }
}

class Author {
  final int id;
  final String fullName;
  final String email;
  final String image;

  Author({required this.id, required this.fullName, required this.email, required this.image});

  factory Author.fromJson(Map<String, dynamic> json) {
    return Author(
      id: json['id'],
      fullName: json['full_name'],
      email: json['email'],
      image: json['image'] ?? '',
    );
  }
}