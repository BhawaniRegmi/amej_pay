import 'package:apay/model/currency_conversion_model.dart';
import 'package:apay/model/dashboard.dart';
import 'package:apay/service/api_service.dart';

class CurrencyService {
  final ApiService _apiService = ApiService();

  List<Currency> getCurrencies() => Currency.currencies;

  Future<CurrencyConversionModel> convert({
    required String fromCurrency,
    required String toCurrency,
    required String amount,
  }) async {
    return await _apiService.convertCurrency(
      fromCurrency: fromCurrency,
      toCurrency: toCurrency,
      amount: amount,
    );
  }

  Future<DashboardModel> getDashboard() async => await _apiService.getDashboard();

  Future<double> getWalletBalance() async {
    final dashboard = await _apiService.getDashboard();
    return dashboard.wallet.balance;
  }
}