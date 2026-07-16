import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/service_cost.dart';
import 'package:samhori_account_app/customers/repositories/service_cost_repository.dart';

class SellerCostController extends GetxController {
  final ServiceCostRepository _repository = ServiceCostRepository();
  final costs = <ServiceCost>[].obs;
  final totalCosts = 0.0.obs;
  final isLoading = false.obs;

  int? _sellerId;

  void init(int sellerId) {
    _sellerId = sellerId;
    loadCosts();
  }

  Future<void> loadCosts() async {
    if (_sellerId == null) return;
    isLoading.value = true;
    final results = await Future.wait([
      _repository.getBySellerId(_sellerId!),
      _repository.getTotalForSeller(_sellerId!),
    ]);
    costs.value = results[0] as List<ServiceCost>;
    totalCosts.value = results[1] as double;
    isLoading.value = false;
  }
}
