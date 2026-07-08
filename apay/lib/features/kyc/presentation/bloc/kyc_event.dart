import 'package:apay/features/kyc/domain/entities/address.dart';
import 'package:apay/features/kyc/domain/entities/document_type.dart';
import 'package:apay/features/kyc/domain/entities/gender.dart';
import 'package:apay/features/kyc/domain/entities/image_data.dart';
import 'package:apay/features/kyc/domain/entities/marital_status.dart';
import 'package:apay/features/kyc/domain/entities/spouse_info.dart';

import 'package:equatable/equatable.dart';

abstract class KycEvent extends Equatable {
  const KycEvent();

  @override
  List<Object?> get props => [];
}

class LoadUserProfileEvent extends KycEvent {}

class UpdateGenderEvent extends KycEvent {
  final Gender gender;
  const UpdateGenderEvent(this.gender);

  @override
  List<Object?> get props => [gender];
}

class UpdateMaritalStatusEvent extends KycEvent {
  final MaritalStatus maritalStatus;
  const UpdateMaritalStatusEvent(this.maritalStatus);

  @override
  List<Object?> get props => [maritalStatus];
}

class UpdateSpouseInfoEvent extends KycEvent {
  final SpouseInfo spouseInfo;
  const UpdateSpouseInfoEvent(this.spouseInfo);

  @override
  List<Object?> get props => [spouseInfo];
}

class UpdatePermanentAddressEvent extends KycEvent {
  final Address address;
  const UpdatePermanentAddressEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class UpdateTemporaryAddressEvent extends KycEvent {
  final Address address;
  const UpdateTemporaryAddressEvent(this.address);

  @override
  List<Object?> get props => [address];
}

class ToggleSameAddressEvent extends KycEvent {
  final bool isSame;
  const ToggleSameAddressEvent(this.isSame);

  @override
  List<Object?> get props => [isSame];
}

class SelectDocumentTypeEvent extends KycEvent {
  final DocumentType documentType;
  const SelectDocumentTypeEvent(this.documentType);

  @override
  List<Object?> get props => [documentType];
}

class PickFrontIdImageEvent extends KycEvent {
  final ImageData imageData;
  const PickFrontIdImageEvent(this.imageData);

  @override
  List<Object?> get props => [imageData];
}

class PickBackIdImageEvent extends KycEvent {
  final ImageData imageData;
  const PickBackIdImageEvent(this.imageData);

  @override
  List<Object?> get props => [imageData];
}

class PickSelfieImageEvent extends KycEvent {
  final ImageData imageData;
  const PickSelfieImageEvent(this.imageData);

  @override
  List<Object?> get props => [imageData];
}

class DeleteFrontIdImageEvent extends KycEvent {}

class DeleteBackIdImageEvent extends KycEvent {}

class DeleteSelfieImageEvent extends KycEvent {}

class UpdateCriminalRecordEvent extends KycEvent {
  final bool hasNoCriminalRecord;
  const UpdateCriminalRecordEvent(this.hasNoCriminalRecord);

  @override
  List<Object?> get props => [hasNoCriminalRecord];
}

class ValidateFormEvent extends KycEvent {}

class SubmitFormEvent extends KycEvent {}

class GoToStepEvent extends KycEvent {
  final int step;
  const GoToStepEvent(this.step);

  @override
  List<Object?> get props => [step];
}

class NextStepEvent extends KycEvent {}

class PreviousStepEvent extends KycEvent {}
