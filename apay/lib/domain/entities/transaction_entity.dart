class TransactionEntity {
  final String id;
  final double amount;
  final TransactionUserEntity to;
  final String remarks;
  final DateTime date;
  final TransactionUserEntity author;
  final String title;
  final bool status;
  final String direction;

  TransactionEntity({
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

  factory TransactionEntity.fromJson(Map<String, dynamic> json) {
    return TransactionEntity(
      id: json['id']?.toString() ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      to: TransactionUserEntity.fromJson(json['to'] ?? {}),
      remarks: json['remarks']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      author: TransactionUserEntity.fromJson(json['author'] ?? {}),
      title: json['title']?.toString() ?? '',
      status: json['status'] ?? false,
      direction: json['direction']?.toString() ?? '',
    );
  }

  bool get isReceived => direction.toLowerCase() == 'received';
  bool get isSent => direction.toLowerCase() == 'sent';

  String getFormattedAmount(String symbol) {
    final prefix = isReceived ? '+' : '-';
    return '$prefix$symbol${amount.toStringAsFixed(2)}';
  }

  String getFormattedDate() {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final txDate = DateTime(date.year, date.month, date.day);

    if (txDate == today) {
      return 'Today, ${_formatTime(date)}';
    } else if (txDate == today.subtract(const Duration(days: 1))) {
      return 'Yesterday, ${_formatTime(date)}';
    }
    return '${_formatMonth(date)} ${date.day}, ${_formatTime(date)}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatMonth(DateTime date) {
    const months = ['Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', 'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec'];
    return months[date.month - 1];
  }
}

class TransactionUserEntity {
  final int id;
  final String fullName;
  final String email;
  final String image;

  TransactionUserEntity({
    required this.id,
    required this.fullName,
    required this.email,
    required this.image,
  });

  factory TransactionUserEntity.fromJson(Map<String, dynamic> json) {
    return TransactionUserEntity(
      id: json['id'] ?? 0,
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
    );
  }

  String getDisplayName() {
    if (fullName.isNotEmpty) return fullName;
    return email.split('@').first;
  }
}