class Address {
  final String country;
  final String stateProvince;
  final String district;
  final String cityMunicipality;
  final String wardNumber;
  final String streetTole;
  final String? postalCode;

  const Address({
    required this.country,
    required this.stateProvince,
    required this.district,
    required this.cityMunicipality,
    required this.wardNumber,
    required this.streetTole,
    this.postalCode,
  });

  Address copyWith({
    String? country,
    String? stateProvince,
    String? district,
    String? cityMunicipality,
    String? wardNumber,
    String? streetTole,
    String? postalCode,
  }) {
    return Address(
      country: country ?? this.country,
      stateProvince: stateProvince ?? this.stateProvince,
      district: district ?? this.district,
      cityMunicipality: cityMunicipality ?? this.cityMunicipality,
      wardNumber: wardNumber ?? this.wardNumber,
      streetTole: streetTole ?? this.streetTole,
      postalCode: postalCode ?? this.postalCode,
    );
  }

  bool get isComplete {
    return country.isNotEmpty &&
        stateProvince.isNotEmpty &&
        district.isNotEmpty &&
        cityMunicipality.isNotEmpty &&
        wardNumber.isNotEmpty &&
        streetTole.isNotEmpty;
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Address &&
        other.country == country &&
        other.stateProvince == stateProvince &&
        other.district == district &&
        other.cityMunicipality == cityMunicipality &&
        other.wardNumber == wardNumber &&
        other.streetTole == streetTole &&
        other.postalCode == postalCode;
  }

  @override
  int get hashCode {
    return Object.hash(
      country,
      stateProvince,
      district,
      cityMunicipality,
      wardNumber,
      streetTole,
      postalCode,
    );
  }
}