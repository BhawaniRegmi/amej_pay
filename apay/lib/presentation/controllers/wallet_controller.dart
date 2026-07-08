import 'package:get/get.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/entities/dashboard_entity.dart';

class WalletController extends GetxController {
  final WalletRepository _repository = WalletRepository();

  final Rx<DashboardEntity?> dashboard = Rx<DashboardEntity?>(null);
  final RxDouble balance = 0.0.obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString error = ''.obs;

  @override
  void onInit() {
    super.onInit();
    fetchDashboard();
  }

  Future<void> fetchDashboard({bool forceRefresh = false}) async {
    if (forceRefresh) {
      isRefreshing.value = true;
    } else {
      isLoading.value = true;
    }
    error.value = '';

    try {
      final result = await _repository.getDashboard(forceRefresh: forceRefresh);
      dashboard.value = result;
      balance.value = result.wallet.balance;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> refresh() async {
    await fetchDashboard(forceRefresh: true);
  }

  List<RecentActivityEntity> get recentActivities =>
      dashboard.value?.recentActivity ?? [];

  String get currency => dashboard.value?.wallet.currency ?? 'USD';
}