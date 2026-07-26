import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/payment.dart';
import 'package:samhori_account_app/customers/models/service.dart';
import 'package:samhori_account_app/customers/repositories/payment_repository.dart';
import 'package:samhori_account_app/customers/repositories/service_repository.dart';

class ServiceController extends GetxController {
  final ServiceRepository _repository = ServiceRepository();
  final PaymentRepository _paymentRepository = PaymentRepository();
  final services = <Service>[].obs;
  final isLoading = false.obs;

  int? _customerId;

  void init(int customerId) {
    _customerId = customerId;
    loadServices();
  }

  Future<void> loadServices() async {
    if (_customerId == null) return;
    isLoading.value = true;
    try {
      services.value = await _repository.getByCustomerId(_customerId!);
    } finally {
      isLoading.value = false;
    }
  }

  Future<int> addService(Service service, {double? firstPayment}) async {
    final id = await _repository.insert(service);
    if (firstPayment != null && firstPayment > 0) {
      await _paymentRepository.insert(Payment(
        serviceId: id,
        amount: firstPayment,
        isFirstPayment: true,
        createdAt: DateTime.now(),
      ));
    }
    await loadServices();
    return id;
  }

  Future<void> updateService(Service service) async {
    await _repository.update(service);
    await loadServices();
  }

  Future<void> deleteService(int id) async {
    await _repository.delete(id);
    await loadServices();
  }
}
