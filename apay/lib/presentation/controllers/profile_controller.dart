import 'package:get/get.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/entities/profile_entity.dart';

class ProfileController extends GetxController {
  final WalletRepository _repository = WalletRepository();

  final Rx<ProfileEntity?> profile = Rx<ProfileEntity?>(null);
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchProfile();
  }

  Future<void> fetchProfile({bool forceRefresh = false}) async {
    if (forceRefresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    error.value = '';

    try {
      final result = await _repository.getProfile();
      profile.value = result;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> refresh() async {
    await fetchProfile(forceRefresh: true);
  }

  String get displayName => profile.value?.author.getDisplayName() ?? '';
  String get initials => profile.value?.author.getInitials() ?? '?';
  String get email => profile.value?.author.email ?? '';
  String get image => profile.value?.author.image ?? '';
  double get coins => profile.value?.coins ?? 0.0;
}