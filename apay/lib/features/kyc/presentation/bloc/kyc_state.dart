import 'package:apay/features/kyc/data/models/kyc_model.dart';
import 'package:apay/features/kyc/domain/entities/address.dart';
import 'package:apay/features/kyc/domain/entities/document_type.dart';
import 'package:apay/features/kyc/domain/entities/gender.dart';
import 'package:apay/features/kyc/domain/entities/image_data.dart';
import 'package:apay/features/kyc/domain/entities/marital_status.dart';
import 'package:apay/features/kyc/domain/entities/spouse_info.dart';

import 'package:equatable/equatable.dart';
import '../../domain/entities/user_profile.dart' show UserProfile;

enum KycStatus {
  initial,
  loading,
  loaded,
  validating,
  valid,
  invalid,
  submitting,
  submitted,
  error,
}

class KycState extends Equatable {
  final KycStatus status;
  final UserProfile? userProfile;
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
  final int currentStep;
  final bool hasNoCriminalRecord;
  final Map<String, String?> validationErrors;
  final KycModel? submittedKycModel;
  final String? errorMessage;

  const KycState({
    this.status = KycStatus.initial,
    this.userProfile,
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
    this.currentStep = 0,
    this.hasNoCriminalRecord = false,
    this.validationErrors = const {},
    this.submittedKycModel,
    this.errorMessage,
  });

  static const int totalSteps = 5;

  KycState copyWith({
    KycStatus? status,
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
    int? currentStep,
    bool? hasNoCriminalRecord,
    Map<String, String?>? validationErrors,
    KycModel? submittedKycModel,
    String? errorMessage,
  }) {
    return KycState(
      status: status ?? this.status,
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
      currentStep: currentStep ?? this.currentStep,
      hasNoCriminalRecord: hasNoCriminalRecord ?? this.hasNoCriminalRecord,
      validationErrors: validationErrors ?? this.validationErrors,
      submittedKycModel: submittedKycModel ?? this.submittedKycModel,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  bool get isGenderValid => gender != null;
  bool get isMaritalStatusValid => maritalStatus != null;
  bool get isSpouseInfoValid =>
      maritalStatus?.requiresSpouseInfo != true ||
      (spouseInfo != null && spouseInfo!.fullName.isNotEmpty);
  bool get isPermanentAddressValid =>
      permanentAddress != null && permanentAddress!.isComplete;
  bool get isTemporaryAddressValid =>
      isSameAddress ||
      (temporaryAddress != null && temporaryAddress!.isComplete);
  bool get isDocumentTypeValid => documentType != null;
  bool get isFrontIdImageValid => frontIdImage != null;
  bool get isBackIdImageValid => backIdImage != null;
  bool get isSelfieImageValid => selfieImage != null;

  bool get isPersonalInfoValid =>
      isGenderValid && isMaritalStatusValid && isSpouseInfoValid;
  bool get isIdentityValid =>
      isDocumentTypeValid && isFrontIdImageValid && isBackIdImageValid;
  bool get isAddressValid => isPermanentAddressValid && isTemporaryAddressValid;
  bool get isSelfieValid => isSelfieImageValid;

  bool get isStep0Valid => userProfile != null;
  bool get isStep1Valid => isPersonalInfoValid;
  bool get isStep2Valid => isIdentityValid;
  bool get isStep3Valid => isAddressValid;
  bool get isStep4Valid => isSelfieValid;

  KycModel toKycModel() {
    return KycModel(
      userProfile: userProfile!,
      gender: gender,
      maritalStatus: maritalStatus,
      spouseInfo: spouseInfo,
      permanentAddress: permanentAddress,
      temporaryAddress: isSameAddress ? permanentAddress : temporaryAddress,
      isSameAddress: isSameAddress,
      documentType: documentType,
      frontIdImage: frontIdImage,
      backIdImage: backIdImage,
      selfieImage: selfieImage,
      hasNoCriminalRecord: hasNoCriminalRecord,
    );
  }

  @override
  List<Object?> get props => [
    status,
    userProfile,
    gender,
    maritalStatus,
    spouseInfo,
    permanentAddress,
    temporaryAddress,
    isSameAddress,
    documentType,
    frontIdImage,
    backIdImage,
    selfieImage,
    currentStep,
    hasNoCriminalRecord,
    validationErrors,
    submittedKycModel,
    errorMessage,
  ];
}








