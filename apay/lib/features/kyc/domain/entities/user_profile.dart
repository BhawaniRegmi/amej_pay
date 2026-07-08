class UserProfile {
  final String firstName;
  final String lastName;
  final String fullName;
  final String email;
  final String? phoneNumber;

  const UserProfile({
    required this.firstName,
    required this.lastName,
    required this.fullName,
    required this.email,
    this.phoneNumber,
  });

  UserProfile copyWith({
    String? firstName,
    String? lastName,
    String? fullName,
    String? email,
    String? phoneNumber,
  }) {
    return UserProfile(
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      fullName: fullName ?? this.fullName,
      email: email ?? this.email,
      phoneNumber: phoneNumber ?? this.phoneNumber,
    );
  }
}