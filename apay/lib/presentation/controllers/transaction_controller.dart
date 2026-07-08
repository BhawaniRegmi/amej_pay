import 'package:get/get.dart';
import '../../data/repositories/wallet_repository.dart';
import '../../domain/entities/transaction_entity.dart';

class TransactionController extends GetxController {
  final WalletRepository _repository = WalletRepository();

  final RxList<TransactionEntity> transactions = <TransactionEntity>[].obs;
  final RxBool isLoading = false.obs;
  final RxBool isRefreshing = false.obs;
  final RxString error = ''.obs;
  final RxInt currentPage = 1.obs;
  final RxBool hasMore = true.obs;

  @override
  void onInit() {
    super.onInit();
    fetchTransactions();
  }

  Future<void> fetchTransactions({bool forceRefresh = false}) async {
    if (forceRefresh) {
      isRefreshing.value = true;
      currentPage.value = 1;
    } else {
      isLoading.value = true;
    }
    error.value = '';

    try {
      final result = await _repository.getTransactions(page: currentPage.value);
      if (forceRefresh || currentPage.value == 1) {
        transactions.value = result;
      } else {
        transactions.addAll(result);
      }
      hasMore.value = result.isNotEmpty;
    } catch (e) {
      error.value = e.toString();
    } finally {
      isLoading.value = false;
      isRefreshing.value = false;
    }
  }

  Future<void> loadMore() async {
    if (!hasMore.value || isLoading.value) return;
    currentPage.value++;
    await fetchTransactions();
  }

  Future<void> refresh() async {
    currentPage.value = 1;
    await fetchTransactions(forceRefresh: true);
  }
}