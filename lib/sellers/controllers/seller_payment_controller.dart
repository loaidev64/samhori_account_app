import 'package:get/get.dart';
import 'package:samhori_account_app/sellers/models/seller_payment.dart';
import 'package:samhori_account_app/sellers/repositories/seller_payment_repository.dart';

class SellerPaymentController extends GetxController {
  final SellerPaymentRepository _repository = SellerPaymentRepository();
  final payments = <SellerPayment>[].obs;
  final totalPaid = 0.0.obs;
  final isLoading = false.obs;

  int? _sellerId;
  int? _customerId;

  void init(int sellerId, {int? customerId}) {
    _sellerId = sellerId;
    _customerId = customerId;
    loadPayments();
  }

  Future<void> loadPayments() async {
    if (_sellerId == null) return;
    isLoading.value = true;
    final results = await Future.wait([
      _repository.getBySellerId(_sellerId!, customerId: _customerId),
      _repository.getTotalForSeller(_sellerId!, customerId: _customerId),
    ]);
    payments.value = results[0] as List<SellerPayment>;
    totalPaid.value = results[1] as double;
    isLoading.value = false;
  }

  Future<void> addPayment(double amount, int customerId) async {
    final now = DateTime.now();
    await _repository.insert(SellerPayment(
      sellerId: _sellerId!,
      customerId: customerId,
      amount: amount,
      createdAt: now,
    ));
    await loadPayments();
  }

  Future<void> deletePayment(int id) async {
    await _repository.delete(id);
    await loadPayments();
  }
}
