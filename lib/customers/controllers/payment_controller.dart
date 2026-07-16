import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/payment.dart';
import 'package:samhori_account_app/customers/repositories/payment_repository.dart';

class PaymentController extends GetxController {
  final PaymentRepository _repository = PaymentRepository();
  final payments = <Payment>[].obs;
  final totalPaid = 0.0.obs;
  final isLoading = false.obs;

  int? _serviceId;

  void init(int serviceId) {
    _serviceId = serviceId;
    loadPayments();
  }

  Future<void> loadPayments() async {
    if (_serviceId == null) return;
    isLoading.value = true;
    final results = await Future.wait([
      _repository.getByServiceId(_serviceId!),
      _repository.getTotalForService(_serviceId!),
    ]);
    payments.value = results[0] as List<Payment>;
    totalPaid.value = results[1] as double;
    isLoading.value = false;
  }

  Future<bool> addPayment(
    double amount, {
    required double servicePrice,
    required double firstPayment,
  }) async {
    final newTotal = firstPayment + totalPaid.value + amount;
    if (newTotal > servicePrice) {
      Get.snackbar(
        'خطأ',
        'المبلغ الإجمالي يتجاوز سعر الخدمة. المتبقي: \$${(servicePrice - firstPayment - totalPaid.value).toStringAsFixed(2)}',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.context?.theme.colorScheme.error,
        colorText: Get.context?.theme.colorScheme.onError,
      );
      return false;
    }
    final now = DateTime.now();
    await _repository.insert(Payment(
      serviceId: _serviceId!,
      amount: amount,
      createdAt: now,
    ));
    await loadPayments();
    return true;
  }

  Future<void> deletePayment(int id) async {
    await _repository.delete(id);
    await loadPayments();
  }
}
