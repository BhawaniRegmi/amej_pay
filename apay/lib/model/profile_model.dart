// lib/models/phone_model.dart
class PhoneModel {
  final int id;
  final String phone;
  final bool status;
  final PhoneAuthor author;

  PhoneModel({
    required this.id,
    required this.phone,
    required this.status,
    required this.author,
  });

  factory PhoneModel.fromJson(Map<String, dynamic> json) {
    return PhoneModel(
      id: json['id'] ?? 0,
      phone: json['phone'] ?? '',
      status: json['status'] ?? false,
      author: PhoneAuthor.fromJson(json['author'] ?? {}),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'phone': phone,
      'status': status,
      'author': author.toJson(),
    };
  }
}

class PhoneAuthor {
  final int id;
  final String fullName;
  final String email;
  final String image;

  PhoneAuthor({
    required this.id,
    required this.fullName,
    required this.email,
    required this.image,
  });

  factory PhoneAuthor.fromJson(Map<String, dynamic> json) {
    return PhoneAuthor(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      image: json['image'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'full_name': fullName, 'email': email, 'image': image};
  }
}

class ProfileModel {
  final String id;
  final double coins;
  final AuthorModel author;
  final RateModel rate;

  ProfileModel({
    required this.id,
    required this.coins,
    required this.author,
    required this.rate,
  });

  // factory ProfileModel.fromJson(Map<String, dynamic>? json) {
  //   if (json == null) {
  //     return ProfileModel(
  //       id: '',
  //       coins: 0.0,
  //       author: AuthorModel.fromJson(null),
  //       rate: RateModel.fromJson(null),
  //     );
  //   }

  //   return ProfileModel(
  //     id: json['id']?.toString() ?? '',
  //     coins: (json['coins'] ?? 0).toDouble(),
  //     author: AuthorModel.fromJson(json['author']),
  //     rate: RateModel.fromJson(json['rate']),
  //   );
  // }

  factory ProfileModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return ProfileModel(
        id: '',
        coins: 0.0,
        author: AuthorModel.fromJson(null),
        rate: RateModel.fromJson(null),
      );
    }

    return ProfileModel(
      id: json['id']?.toString() ?? '',
      coins: ((json['coins'] ?? 0).toDouble()) / 100,
      author: AuthorModel.fromJson(json['author']),
      rate: RateModel.fromJson(json['rate']),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'coins': coins,
      'author': author.toJson(),
      'rate': rate.toJson(),
    };
  }

  ProfileModel copyWith({
    String? id,
    double? coins,
    AuthorModel? author,
    RateModel? rate,
  }) {
    return ProfileModel(
      id: id ?? this.id,
      coins: coins ?? this.coins,
      author: author ?? this.author,
      rate: rate ?? this.rate,
    );
  }
}

class AuthorModel {
  final int id;
  final String firstName;
  final String middleName;
  final String lastName;
  final String fullName;
  final String email;
  final String image;
  final int notificationCount;
  final List<AuthorPhone> authorphone;
  final List<UserAddress> useraddress;
  final String qrcode;

  AuthorModel({
    required this.id,
    required this.firstName,
    required this.middleName,
    required this.lastName,
    required this.fullName,
    required this.email,
    required this.image,
    required this.notificationCount,
    required this.authorphone,
    required this.useraddress,
    required this.qrcode,
  });

  factory AuthorModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AuthorModel(
        id: 0,
        firstName: '',
        middleName: '',
        lastName: '',
        fullName: '',
        email: '',
        image: '',
        notificationCount: 0,
        authorphone: [],
        useraddress: [],
        qrcode: '',
      );
    }

    return AuthorModel(
      id: json['id'] ?? 0,
      firstName: json['first_name']?.toString() ?? '',
      middleName: json['middle_name']?.toString() ?? '',
      lastName: json['last_name']?.toString() ?? '',
      fullName: json['full_name']?.toString() ?? '',
      email: json['email']?.toString() ?? '',
      image: json['image']?.toString() ?? '',
      notificationCount: json['notification_count'] ?? 0,
      authorphone:
          (json['authorphone'] as List?)
              ?.map((e) => AuthorPhone.fromJson(e))
              .toList() ??
          [],
      useraddress:
          (json['useraddress'] as List?)
              ?.map((e) => UserAddress.fromJson(e))
              .toList() ??
          [],
      qrcode: json['qrcode']?.toString() ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'first_name': firstName,
      'middle_name': middleName,
      'last_name': lastName,
      'full_name': fullName,
      'email': email,
      'image': image,
      'notification_count': notificationCount,
      'authorphone': authorphone.map((e) => e.toJson()).toList(),
      'useraddress': useraddress.map((e) => e.toJson()).toList(),
      'qrcode': qrcode,
    };
  }

  AuthorModel copyWith({
    int? id,
    String? firstName,
    String? middleName,
    String? lastName,
    String? fullName,
    String? email,
    String? image,
    int? notificationCount,
    List<AuthorPhone>? authorphone,
    List<UserAddress>? useraddress,
    String? qrcode,
  }) {
    return AuthorModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      middleName: middleName ?? this.middleName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      image: image ?? this.image,
      notificationCount: notificationCount ?? this.notificationCount,
      authorphone: authorphone ?? this.authorphone,
      useraddress: useraddress ?? this.useraddress,
      qrcode: qrcode ?? this.qrcode,
    );
  }

  // Helper method to get display name
  String getDisplayName() {
    if (fullName.isNotEmpty) return fullName;
    if (firstName.isNotEmpty && lastName.isNotEmpty) {
      return '$firstName $lastName';
    }
    if (firstName.isNotEmpty) return firstName;
    if (lastName.isNotEmpty) return lastName;
    return email.split('@').first;
  }

  // Helper method to get initials
  String getInitials() {
    String initials = '';
    if (firstName.isNotEmpty) {
      initials += firstName[0].toUpperCase();
    }
    if (lastName.isNotEmpty) {
      initials += lastName[0].toUpperCase();
    }
    if (initials.isEmpty && email.isNotEmpty) {
      initials = email[0].toUpperCase();
    }
    return initials;
  }
}

class RateModel {
  final int buy;
  final int sell;

  RateModel({required this.buy, required this.sell});

  factory RateModel.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return RateModel(buy: 0, sell: 0);
    }

    return RateModel(buy: json['buy'] ?? 0, sell: json['sell'] ?? 0);
  }

  Map<String, dynamic> toJson() {
    return {'buy': buy, 'sell': sell};
  }

  RateModel copyWith({int? buy, int? sell}) {
    return RateModel(buy: buy ?? this.buy, sell: sell ?? this.sell);
  }

  // Helper method to get formatted buy rate
  String getFormattedBuyRate() {
    return '\$$buy';
  }

  // Helper method to get formatted sell rate
  String getFormattedSellRate() {
    return '\$$sell';
  }

  // Helper method to get rate difference
  int getRateDifference() {
    return sell - buy;
  }
}

// New model for AuthorPhone
class AuthorPhone {
  final int id;
  final String phone;
  final bool isVerified;

  AuthorPhone({
    required this.id,
    required this.phone,
    required this.isVerified,
  });

  factory AuthorPhone.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return AuthorPhone(id: 0, phone: '', isVerified: false);
    }

    return AuthorPhone(
      id: json['id'] ?? 0,
      phone: json['phone']?.toString() ?? '',
      isVerified: json['is_verified'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {'id': id, 'phone': phone, 'is_verified': isVerified};
  }
}

// New model for UserAddress
class UserAddress {
  final int id;
  final String address;
  final String city;
  final String state;
  final String country;
  final String zipCode;
  final bool isDefault;

  UserAddress({
    required this.id,
    required this.address,
    required this.city,
    required this.state,
    required this.country,
    required this.zipCode,
    required this.isDefault,
  });

  factory UserAddress.fromJson(Map<String, dynamic>? json) {
    if (json == null) {
      return UserAddress(
        id: 0,
        address: '',
        city: '',
        state: '',
        country: '',
        zipCode: '',
        isDefault: false,
      );
    }

    return UserAddress(
      id: json['id'] ?? 0,
      address: json['address']?.toString() ?? '',
      city: json['city']?.toString() ?? '',
      state: json['state']?.toString() ?? '',
      country: json['country']?.toString() ?? '',
      zipCode: json['zip_code']?.toString() ?? '',
      isDefault: json['is_default'] ?? false,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'address': address,
      'city': city,
      'state': state,
      'country': country,
      'zip_code': zipCode,
      'is_default': isDefault,
    };
  }

  // Helper method to get full address
  String getFullAddress() {
    List<String> parts = [];
    if (address.isNotEmpty) parts.add(address);
    if (city.isNotEmpty) parts.add(city);
    if (state.isNotEmpty) parts.add(state);
    if (zipCode.isNotEmpty) parts.add(zipCode);
    if (country.isNotEmpty) parts.add(country);
    return parts.join(', ');
  }
}

class AuthorInfo {
  final int id;
  final String fullName;
  final String email;
  final String image;

  AuthorInfo({
    required this.id,
    required this.fullName,
    required this.email,
    required this.image,
  });

  factory AuthorInfo.fromJson(Map<String, dynamic> json) {
    return AuthorInfo(
      id: json['id'] ?? 0,
      fullName: json['full_name'] ?? '',
      email: json['email'] ?? '',
      image: json['image'] ?? '',
    );
  }
}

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

// lib/models/transaction_model.dart
class TransactionModel {
  final String id;
  final double amount;
  final TransactionUser to;
  final String remarks;
  final DateTime date;
  final TransactionUser author;
  final String title;
  final bool status;
  final String direction;

  TransactionModel({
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

  factory TransactionModel.fromJson(Map<String, dynamic> json) {
    return TransactionModel(
      id: json['id']?.toString() ?? '',
      amount: (json['amount'] ?? 0).toDouble(),
      to: TransactionUser.fromJson(json['to'] ?? {}),
      remarks: json['remarks']?.toString() ?? '',
      date: DateTime.tryParse(json['date']?.toString() ?? '') ?? DateTime.now(),
      author: TransactionUser.fromJson(json['author'] ?? {}),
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
    if (date.day == now.day &&
        date.month == now.month &&
        date.year == now.year) {
      return 'Today, ${_formatTime(date)}';
    } else if (date.day == now.day - 1 &&
        date.month == now.month &&
        date.year == now.year) {
      return 'Yesterday, ${_formatTime(date)}';
    }
    return '${_formatMonth(date)} ${date.day}, ${_formatTime(date)}';
  }

  String _formatTime(DateTime date) {
    return '${date.hour.toString().padLeft(2, '0')}:${date.minute.toString().padLeft(2, '0')}';
  }

  String _formatMonth(DateTime date) {
    const months = [
      'Jan',
      'Feb',
      'Mar',
      'Apr',
      'May',
      'Jun',
      'Jul',
      'Aug',
      'Sep',
      'Oct',
      'Nov',
      'Dec',
    ];
    return months[date.month - 1];
  }
}

class TransactionUser {
  final int id;
  final String fullName;
  final String email;
  final String image;

  TransactionUser({
    required this.id,
    required this.fullName,
    required this.email,
    required this.image,
  });

  factory TransactionUser.fromJson(Map<String, dynamic> json) {
    return TransactionUser(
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


