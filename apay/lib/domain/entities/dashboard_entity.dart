class DashboardEntity {
  final WalletEntity wallet;
  final List<RecentActivityEntity> recentActivity;

  DashboardEntity({
    required this.wallet,
    required this.recentActivity,
  });

  factory DashboardEntity.fromJson(Map<String, dynamic> json) {
    return DashboardEntity(
      wallet: WalletEntity.fromJson(json['wallet'] ?? {}),
      recentActivity: (json['recent_activity'] as List? ?? [])
          .map((item) => RecentActivityEntity.fromJson(item))
          .toList(),
    );
  }
}

class WalletEntity {
  final String walletId;
  final double balance;
  final String currency;

  WalletEntity({
    required this.walletId,
    required this.balance,
    required this.currency,
  });

  factory WalletEntity.fromJson(Map<String, dynamic> json) {
    return WalletEntity(
      walletId: json['wallet_id'] ?? '',
      balance: (json['balance'] ?? 0).toDouble(),
      currency: json['currency'] ?? 'USD',
    );
  }
}

class RecentActivityEntity {
  final String id;
  final double amount;
  final UserEntity to;
  final String remarks;
  final DateTime date;
  final UserEntity author;
  final String title;
  final bool status;
  final String direction;

  RecentActivityEntity({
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

  factory RecentActivityEntity.fromJson(Map<String, dynamic> json) {
    return RecentActivityEntity(
      id: json['id'] ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      to: UserEntity.fromJson(json['to'] ?? {}),
      remarks: json['remarks'] ?? '',
      date: DateTime.tryParse(json['date'] ?? '') ?? DateTime.now(),
      author: UserEntity.fromJson(json['author'] ?? {}),
      title: json['title'] ?? '',
      status: json['status'] ?? false,
      direction: json['direction'] ?? '',
    );
  }

  bool get isReceived => direction.toLowerCase() == 'received';
  bool get isSent => direction.toLowerCase() == 'sent';
}

class UserEntity {
  final int id;
  final String fullName;
  final String email;
  final String image;

  UserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.image,
  });

  factory UserEntity.fromJson(Map<String, dynamic> json) {
    return UserEntity(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      image: json['image'] ?? '',
    );
  }

  String get displayName => fullName.isNotEmpty ? fullName : email.split('@').first;
  String get initials {
    if (fullName.isEmpty) return email.isNotEmpty ? email[0].toUpperCase() : '?';
    final parts = fullName.split(' ');
    if (parts.length >= 2) {
      return '${parts[0][0]}${parts[1][0]}'.toUpperCase();
    }
    return fullName[0].toUpperCase();
  }
}