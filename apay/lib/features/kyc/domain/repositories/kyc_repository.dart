import 'package:apay/features/kyc/data/models/kyc_model.dart';
import 'package:apay/features/kyc/domain/entities/user_profile.dart';

abstract class KycRepository {
  Future<KycModel?> submitKyc(KycModel kycModel);
  KycModel? getLastSubmittedKyc();
  Future<UserProfile> getUserProfile();
}