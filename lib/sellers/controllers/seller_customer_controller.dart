import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/service_cost.dart';
import 'package:samhori_account_app/customers/repositories/service_cost_repository.dart';
import 'package:samhori_account_app/sellers/models/seller_payment.dart';
import 'package:samhori_account_app/sellers/repositories/seller_payment_repository.dart';

class SellerCustomerController extends GetxController {
  final ServiceCostRepository _costRepository = ServiceCostRepository();
  final SellerPaymentRepository _paymentRepository = SellerPaymentRepository();
  final costs = <ServiceCost>[].obs;
  final payments = <SellerPayment>[].obs;
  final totalCosts = 0.0.obs;
  final totalPaid = 0.0.obs;
  final isLoading = false.obs;

  int? _sellerId;
  int? _customerId;

  void init(int sellerId, int customerId) {
    _sellerId = sellerId;
    _customerId = customerId;
    loadAll();
  }

  Future<void> loadAll() async {
    if (_sellerId == null || _customerId == null) return;
    isLoading.value = true;
    final results = await Future.wait([
      _costRepository.getBySellerAndCustomer(_sellerId!, _customerId!),
      _costRepository.getTotalForSellerAndCustomer(_sellerId!, _customerId!),
      _paymentRepository.getBySellerId(_sellerId!, customerId: _customerId),
      _paymentRepository.getTotalForSeller(_sellerId!, customerId: _customerId),
    ]);
    costs.value = results[0] as List<ServiceCost>;
    totalCosts.value = results[1] as double;
    payments.value = results[2] as List<SellerPayment>;
    totalPaid.value = results[3] as double;
    isLoading.value = false;
  }

  Future<void> addPayment(double amount) async {
    final now = DateTime.now();
    await _paymentRepository.insert(SellerPayment(
      sellerId: _sellerId!,
      customerId: _customerId,
      amount: amount,
      createdAt: now,
    ));
    await loadAll();
  }

  Future<void> deletePayment(int id) async {
    await _paymentRepository.delete(id);
    await loadAll();
  }
}
