// Activity model for recent transactions
class Activity {
  final String image;
  final String title;
  final String subtitle;
  final double amount;
  final bool isPositive;

  Activity({
    required this.image,
    required this.title,
    required this.subtitle,
    required this.amount,
    required this.isPositive,
  });
}

// Currency model
class Currency {
  final String code;
  final String name;
  final String symbol;
  final double rate;
  final String flag;

  Currency({
    required this.code,
    required this.name,
    required this.symbol,
    required this.rate,
    required this.flag,
  });
}
