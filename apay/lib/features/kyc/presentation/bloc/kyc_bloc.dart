import 'package:apay/features/kyc/domain/entities/marital_status.dart';
import 'package:apay/features/kyc/domain/repositories/kyc_repository.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'kyc_event.dart';
import 'kyc_state.dart';

class KycBloc extends Bloc<KycEvent, KycState> {
  final KycRepository repository;

  KycBloc({required this.repository}) : super(const KycState()) {
    on<LoadUserProfileEvent>(_onLoadUserProfile);
    on<UpdateGenderEvent>(_onUpdateGender);
    on<UpdateMaritalStatusEvent>(_onUpdateMaritalStatus);
    on<UpdateSpouseInfoEvent>(_onUpdateSpouseInfo);
    on<UpdatePermanentAddressEvent>(_onUpdatePermanentAddress);
    on<UpdateTemporaryAddressEvent>(_onUpdateTemporaryAddress);
    on<ToggleSameAddressEvent>(_onToggleSameAddress);
    on<SelectDocumentTypeEvent>(_onSelectDocumentType);
    on<PickFrontIdImageEvent>(_onPickFrontIdImage);
    on<PickBackIdImageEvent>(_onPickBackIdImage);
    on<PickSelfieImageEvent>(_onPickSelfieImage);
    on<DeleteFrontIdImageEvent>(_onDeleteFrontIdImage);
    on<DeleteBackIdImageEvent>(_onDeleteBackIdImage);
    on<DeleteSelfieImageEvent>(_onDeleteSelfieImage);
    on<UpdateCriminalRecordEvent>(_onUpdateCriminalRecord);
    on<ValidateFormEvent>(_onValidateForm);
    on<SubmitFormEvent>(_onSubmitForm);
    on<GoToStepEvent>(_onGoToStep);
    on<NextStepEvent>(_onNextStep);
    on<PreviousStepEvent>(_onPreviousStep);
  }

  Future<void> _onLoadUserProfile(
    LoadUserProfileEvent event,
    Emitter<KycState> emit,
  ) async {
    emit(state.copyWith(status: KycStatus.loading));
    try {
      final userProfile = await repository.getUserProfile();
      emit(state.copyWith(status: KycStatus.loaded, userProfile: userProfile));
    } catch (e) {
      emit(
        state.copyWith(
          status: KycStatus.error,
          errorMessage: 'Failed to load user profile: $e',
        ),
      );
    }
  }

  void _onUpdateGender(UpdateGenderEvent event, Emitter<KycState> emit) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('gender');
    emit(state.copyWith(gender: event.gender, validationErrors: errors));
  }

  void _onUpdateMaritalStatus(
    UpdateMaritalStatusEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('maritalStatus');
    if (event.maritalStatus.requiresSpouseInfo) {
    } else {
      errors.remove('spouseFullName');
      emit(
        state.copyWith(
          maritalStatus: event.maritalStatus,
          spouseInfo: null,
          validationErrors: errors,
        ),
      );
    }
  }

  void _onUpdateSpouseInfo(
    UpdateSpouseInfoEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('spouseFullName');
    emit(
      state.copyWith(spouseInfo: event.spouseInfo, validationErrors: errors),
    );
  }

  void _onUpdatePermanentAddress(
    UpdatePermanentAddressEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('permanentAddress');
    emit(
      state.copyWith(permanentAddress: event.address, validationErrors: errors),
    );
  }

  void _onUpdateTemporaryAddress(
    UpdateTemporaryAddressEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('temporaryAddress');
    emit(
      state.copyWith(temporaryAddress: event.address, validationErrors: errors),
    );
  }

  void _onToggleSameAddress(
    ToggleSameAddressEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('temporaryAddress');
    emit(
      state.copyWith(
        isSameAddress: event.isSame,
        temporaryAddress: event.isSame ? state.permanentAddress : null,
        validationErrors: errors,
      ),
    );
  }

  void _onSelectDocumentType(
    SelectDocumentTypeEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('documentType');
    emit(
      state.copyWith(
        documentType: event.documentType,
        validationErrors: errors,
      ),
    );
  }

  void _onPickFrontIdImage(
    PickFrontIdImageEvent event,
    Emitter<KycState> emit,
  ) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('frontIdImage');
    emit(
      state.copyWith(frontIdImage: event.imageData, validationErrors: errors),
    );
  }

  void _onPickBackIdImage(PickBackIdImageEvent event, Emitter<KycState> emit) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('backIdImage');
    emit(
      state.copyWith(backIdImage: event.imageData, validationErrors: errors),
    );
  }

  void _onPickSelfieImage(PickSelfieImageEvent event, Emitter<KycState> emit) {
    final errors = Map<String, String?>.from(state.validationErrors);
    errors.remove('selfieImage');
    emit(
      state.copyWith(selfieImage: event.imageData, validationErrors: errors),
    );
  }

  void _onDeleteFrontIdImage(
    DeleteFrontIdImageEvent event,
    Emitter<KycState> emit,
  ) {
    emit(state.copyWith(frontIdImage: null));
  }

  void _onDeleteBackIdImage(
    DeleteBackIdImageEvent event,
    Emitter<KycState> emit,
  ) {
    emit(state.copyWith(backIdImage: null));
  }

  void _onDeleteSelfieImage(
    DeleteSelfieImageEvent event,
    Emitter<KycState> emit,
  ) {
    emit(state.copyWith(selfieImage: null));
  }

  void _onUpdateCriminalRecord(
    UpdateCriminalRecordEvent event,
    Emitter<KycState> emit,
  ) {
    emit(state.copyWith(hasNoCriminalRecord: event.hasNoCriminalRecord));
  }

  void _onValidateForm(ValidateFormEvent event, Emitter<KycState> emit) {
    emit(state.copyWith(status: KycStatus.validating));
    final errors = _validateAllFields();
    if (errors.isEmpty) {
      emit(state.copyWith(status: KycStatus.valid, validationErrors: {}));
    } else {
      emit(state.copyWith(status: KycStatus.invalid, validationErrors: errors));
    }
  }

  Map<String, String?> _validateAllFields() {
    final errors = <String, String?>{};

    if (state.gender == null) {
      errors['gender'] = 'Please select your gender';
    }

    if (state.maritalStatus == null) {
      errors['maritalStatus'] = 'Please select your marital status';
    }

    if (state.maritalStatus?.requiresSpouseInfo == true) {
      if (state.spouseInfo == null || state.spouseInfo!.fullName.isEmpty) {
        errors['spouseFullName'] = "Spouse's full name is required";
      }
    }

    if (state.permanentAddress == null || !state.permanentAddress!.isComplete) {
      errors['permanentAddress'] = 'Please complete your permanent address';
    }

    if (!state.isSameAddress &&
        (state.temporaryAddress == null ||
            !state.temporaryAddress!.isComplete)) {
      errors['temporaryAddress'] = 'Please complete your temporary address';
    }

    if (state.documentType == null) {
      errors['documentType'] = 'Please select an identification document type';
    }

    if (state.frontIdImage == null) {
      errors['frontIdImage'] = 'Please upload the front side of your ID';
    }

    if (state.backIdImage == null) {
      errors['backIdImage'] = 'Please upload the back side of your ID';
    }

    if (state.selfieImage == null) {
      errors['selfieImage'] = 'Please upload a selfie';
    }

    return errors;
  }

  Future<void> _onSubmitForm(
    SubmitFormEvent event,
    Emitter<KycState> emit,
  ) async {
    emit(state.copyWith(status: KycStatus.submitting));
    final errors = _validateAllFields();
    if (errors.isNotEmpty) {
      emit(state.copyWith(status: KycStatus.invalid, validationErrors: errors));
      return;
    }

    final kycModel = state.toKycModel();
    print('========== KYC SUBMISSION ==========');
    print(kycModel.toString());
    print('=====================================');

    try {
      await repository.submitKyc(kycModel);
      emit(
        state.copyWith(
          status: KycStatus.submitted,
          submittedKycModel: kycModel,
        ),
      );
    } catch (e) {
      emit(
        state.copyWith(
          status: KycStatus.error,
          errorMessage: 'Failed to submit KYC: $e',
        ),
      );
    }
  }

  void _onGoToStep(GoToStepEvent event, Emitter<KycState> emit) {
    if (event.step >= 0 && event.step < KycState.totalSteps) {
      emit(state.copyWith(currentStep: event.step));
    }
  }

  void _onNextStep(NextStepEvent event, Emitter<KycState> emit) {
    if (state.currentStep < KycState.totalSteps - 1) {
      emit(state.copyWith(currentStep: state.currentStep + 1));
    }
  }

  void _onPreviousStep(PreviousStepEvent event, Emitter<KycState> emit) {
    if (state.currentStep > 0) {
      emit(state.copyWith(currentStep: state.currentStep - 1));
    }
  }
}
