import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/service_cost.dart';
import 'package:samhori_account_app/customers/repositories/service_cost_repository.dart';
import 'package:samhori_account_app/materials/models/material.dart';
import 'package:samhori_account_app/materials/repositories/material_repository.dart';
import 'package:samhori_account_app/sellers/models/seller.dart';
import 'package:samhori_account_app/sellers/repositories/seller_repository.dart';

class ServiceCostController extends GetxController {
  final ServiceCostRepository _repository = ServiceCostRepository();
  final MaterialRepository _materialRepository = MaterialRepository();
  final SellerRepository _sellerRepository = SellerRepository();
  final costs = <ServiceCost>[].obs;
  final totalCosts = 0.0.obs;
  final isLoading = false.obs;
  final allMaterials = <MaterialItem>[].obs;
  final allSellers = <Seller>[].obs;

  int? _serviceId;

  void init(int serviceId) {
    _serviceId = serviceId;
    loadCosts();
    loadAllMaterials();
    loadAllSellers();
  }

  Future<void> loadAllMaterials() async {
    allMaterials.value = await _materialRepository.getAll();
  }

  Future<void> loadAllSellers() async {
    allSellers.value = await _sellerRepository.getAll();
  }

  Future<void> loadCosts() async {
    if (_serviceId == null) return;
    isLoading.value = true;
    final results = await Future.wait([
      _repository.getByServiceId(_serviceId!),
      _repository.getTotalForService(_serviceId!),
    ]);
    costs.value = results[0] as List<ServiceCost>;
    totalCosts.value = results[1] as double;
    isLoading.value = false;
  }

  Future<bool> addCost(
    int? materialId,
    int? quantity,
    double? price,
    int? sellerId,
  ) async {
    if (quantity == null && (price == null || price <= 0)) {
      Get.snackbar(
        'خطأ',
        'عند عدم تحديد الكمية، يجب إدخال السعر',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Get.context?.theme.colorScheme.error,
        colorText: Get.context?.theme.colorScheme.onError,
      );
      return false;
    }
    await _repository.insert(ServiceCost(
      serviceId: _serviceId!,
      materialId: materialId,
      quantity: quantity,
      price: price,
      sellerId: sellerId,
      createdAt: DateTime.now(),
    ));
    await loadCosts();
    return true;
  }

  Future<void> deleteCost(int id) async {
    await _repository.delete(id);
    await loadCosts();
  }
}
