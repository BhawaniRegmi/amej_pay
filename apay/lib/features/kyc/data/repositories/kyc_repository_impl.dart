import '../../domain/entities/user_profile.dart';
import '../../domain/repositories/kyc_repository.dart';
import '../../data/models/kyc_model.dart';

class KycRepositoryImpl implements KycRepository {
  KycModel? _lastSubmittedKyc;

  @override
  Future<KycModel?> submitKyc(KycModel kycModel) async {
    _lastSubmittedKyc = kycModel;
    return _lastSubmittedKyc;
  }

  @override
  KycModel? getLastSubmittedKyc() {
    return _lastSubmittedKyc;
  }

  @override
  Future<UserProfile> getUserProfile() async {
    await Future.delayed(const Duration(milliseconds: 500));
    return const UserProfile(
      firstName: 'John',
      lastName: 'Doe',
      fullName: 'John Doe',
      email: 'john.doe@example.com',
      phoneNumber: '+977-98XXXXXXXX',
    );
  }
}
