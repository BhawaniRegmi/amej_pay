enum MaritalStatus { single, married, divorced, widowed }

extension MaritalStatusExtension on MaritalStatus {
  String get displayName {
    switch (this) {
      case MaritalStatus.single:
        return 'Single';
      case MaritalStatus.married:
        return 'Married';
      case MaritalStatus.divorced:
        return 'Divorced';
      case MaritalStatus.widowed:
        return 'Widowed';
    }
  }

  bool get requiresSpouseInfo => this == MaritalStatus.married;

  static MaritalStatus? fromString(String? value) {
    if (value == null) return null;
    return MaritalStatus.values.firstWhere(
      (e) => e.name == value || e.displayName == value,
      orElse: () => MaritalStatus.single,
    );
  }
}