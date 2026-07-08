import '../../domain/entities/address.dart';
import '../../domain/entities/document_type.dart';
import '../../domain/entities/gender.dart';
import '../../domain/entities/image_data.dart';
import '../../domain/entities/marital_status.dart';
import '../../domain/entities/spouse_info.dart';
import '../../domain/entities/user_profile.dart';

class KycModel {
  final UserProfile userProfile;
  final Gender? gender;
  final MaritalStatus? maritalStatus;
  final SpouseInfo? spouseInfo;
  final Address? permanentAddress;
  final Address? temporaryAddress;
  final bool isSameAddress;
  final DocumentType? documentType;
  final ImageData? frontIdImage;
  final ImageData? backIdImage;
  final ImageData? selfieImage;
  final bool hasNoCriminalRecord;
  final DateTime submittedAt;

  KycModel({
    required this.userProfile,
    this.gender,
    this.maritalStatus,
    this.spouseInfo,
    this.permanentAddress,
    this.temporaryAddress,
    this.isSameAddress = false,
    this.documentType,
    this.frontIdImage,
    this.backIdImage,
    this.selfieImage,
    this.hasNoCriminalRecord = false,
    DateTime? submittedAt,
  }) : submittedAt = submittedAt ?? DateTime.now();

  KycModel copyWith({
    UserProfile? userProfile,
    Gender? gender,
    MaritalStatus? maritalStatus,
    SpouseInfo? spouseInfo,
    Address? permanentAddress,
    Address? temporaryAddress,
    bool? isSameAddress,
    DocumentType? documentType,
    ImageData? frontIdImage,
    ImageData? backIdImage,
    ImageData? selfieImage,
    bool? hasNoCriminalRecord,
    DateTime? submittedAt,
  }) {
    return KycModel(
      userProfile: userProfile ?? this.userProfile,
      gender: gender ?? this.gender,
      maritalStatus: maritalStatus ?? this.maritalStatus,
      spouseInfo: spouseInfo ?? this.spouseInfo,
      permanentAddress: permanentAddress ?? this.permanentAddress,
      temporaryAddress: temporaryAddress ?? this.temporaryAddress,
      isSameAddress: isSameAddress ?? this.isSameAddress,
      documentType: documentType ?? this.documentType,
      frontIdImage: frontIdImage ?? this.frontIdImage,
      backIdImage: backIdImage ?? this.backIdImage,
      selfieImage: selfieImage ?? this.selfieImage,
      hasNoCriminalRecord: hasNoCriminalRecord ?? this.hasNoCriminalRecord,
      submittedAt: submittedAt ?? this.submittedAt,
    );
  }

  @override
  String toString() {
    return '''
KycModel(
  userProfile: UserProfile(
    firstName: ${userProfile.firstName},
    lastName: ${userProfile.lastName},
    fullName: ${userProfile.fullName},
    email: ${userProfile.email},
    phoneNumber: ${userProfile.phoneNumber}
  ),
  gender: ${gender?.displayName ?? 'null'},
  maritalStatus: ${maritalStatus?.displayName ?? 'null'},
  spouseInfo: ${spouseInfo != null ? 'SpouseInfo(fullName: ${spouseInfo!.fullName}, phoneNumber: ${spouseInfo!.phoneNumber}, nationality: ${spouseInfo!.nationality})' : 'null'},
  permanentAddress: ${permanentAddress != null ? 'Address(country: ${permanentAddress!.country}, stateProvince: ${permanentAddress!.stateProvince}, district: ${permanentAddress!.district}, cityMunicipality: ${permanentAddress!.cityMunicipality}, wardNumber: ${permanentAddress!.wardNumber}, streetTole: ${permanentAddress!.streetTole}, postalCode: ${permanentAddress!.postalCode})' : 'null'},
  temporaryAddress: ${temporaryAddress != null ? 'Address(country: ${temporaryAddress!.country}, stateProvince: ${temporaryAddress!.stateProvince}, district: ${temporaryAddress!.district}, cityMunicipality: ${temporaryAddress!.cityMunicipality}, wardNumber: ${temporaryAddress!.wardNumber}, streetTole: ${temporaryAddress!.streetTole}, postalCode: ${temporaryAddress!.postalCode})' : 'null'},
  isSameAddress: $isSameAddress,
  documentType: ${documentType?.displayName ?? 'null'},
  frontIdImage: ${frontIdImage != null ? 'ImageData(path: ${frontIdImage!.path})' : 'null'},
  backIdImage: ${backIdImage != null ? 'ImageData(path: ${backIdImage!.path})' : 'null'},
  selfieImage: ${selfieImage != null ? 'ImageData(path: ${selfieImage!.path})' : 'null'},
  hasNoCriminalRecord: $hasNoCriminalRecord,
  submittedAt: $submittedAt
)
''';
  }
}