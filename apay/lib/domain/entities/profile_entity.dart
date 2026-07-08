class ProfileEntity {
  final String id;
  final double coins;
  final AuthorEntity author;
  final RateEntity rate;

  ProfileEntity({
    required this.id,
    required this.coins,
    required this.author,
    required this.rate,
  });

  factory ProfileEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return ProfileEntity(
        id: '',
        coins: 0.0,
        author: AuthorEntity.fromJson(null),
        rate: RateEntity.fromJson(null),
      );
    }
    return ProfileEntity(
      id: json['id']?.toString() ?? '',
      coins: ((json['coins'] ?? 0).toDouble()) / 100,
      author: AuthorEntity.fromJson(json['author']),
      rate: RateEntity.fromJson(json['rate']),
    );
  }
}

class AuthorEntity {
  final int id;
  final String firstName;
  final String middleName;
  final String lastName;
  final String fullName;
  final String email;
  final String image;
  final int notificationCount;
  final String qrcode;

  AuthorEntity({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.image,
    required this.notificationCount,
    required this.qrcode,
  });

  factory AuthorEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AuthorEntity(
        id: 0,
        firstName: '',
        middleName: '',
        lastName: '',
        fullName: '',
        email: '',
        image: '',
        notificationCount: 0,
        qrcode: '',
      );
    }
    return AuthorEntity(
      id: json['id'] ?? 0,
      firstName: json['first_name']?.toString() ?? '',
      middleName: json['middle_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      notificationCount: json['notification_count'] ?? 0,
      qrcode: json['qrcode']?.toString() ?? '',
    );
  }

  String getDisplayName() {
    if (fullName.isNotEmpty) return fullName;
    if (firstName.isNotEmpty && lastName.isNotEmpty) return '$firstName $lastName';
    if (firstName.isNotEmpty) return firstName;
    if (lastName.isNotEmpty) return lastName;
    return email.split('@').first;
  }

  String getInitials() {
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '${firstName[0]}${lastName[0]}'.toUpperCase();
    }
    if (firstName.isNotEmpty) return firstName[0].toUpperCase();
    if (lastName.isNotEmpty) return lastName[0].toUpperCase();
    return email.isNotEmpty ? email[0].toUpperCase() : '?';
  }
}

class RateEntity {
  final int buy;
  final int sell;

  RateEntity({
    required this.buy,
    required this.sell,
  });

  factory RateEntity.fromJson(Map<String, dynamic>? json) {
    if (json == null) return RateEntity(buy: 0, sell: 0);
    return RateEntity(
      buy: json['buy'] ?? 0,
      sell: json['sell'] ?? 0,
    );
  }

  int get difference => sell - buy;
}