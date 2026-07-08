class SpouseInfo {
  final String fullName;
  final String? phoneNumber;
  final String? nationality;

  const SpouseInfo({
    required this.fullName,
    this.phoneNumber,
    this.nationality,
  });

  SpouseInfo copyWith({
    String? fullName,
    String? phoneNumber,
    String? nationality,
  }) {
    return SpouseInfo(
      fullName: fullName ?? this.fullName,
      phoneNumber: phoneNumber ?? this.phoneNumber,
      nationality: nationality ?? this.nationality,
    );
  }

  bool get isComplete => fullName.isNotEmpty;

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is SpouseInfo &&
        other.fullName == fullName &&
        other.phoneNumber == phoneNumber &&
        other.nationality == nationality;
  }

  @override
  int get hashCode => Object.hash(fullName, phoneNumber, nationality);
}