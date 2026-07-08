enum DocumentType { citizenship, nationalId, passport, drivingLicense }

extension DocumentTypeExtension on DocumentType {
  String get displayName {
    switch (this) {
      case DocumentType.citizenship:
        return 'Citizenship';
      case DocumentType.nationalId:
        return 'National ID';
      case DocumentType.passport:
        return 'Passport';
      case DocumentType.drivingLicense:
        return 'Driving License';
    }
  }

  static DocumentType? fromString(String? value) {
    if (value == null) return null;
    return DocumentType.values.firstWhere(
      (e) => e.name == value || e.displayName == value,
      orElse: () => DocumentType.citizenship,
    );
  }
}