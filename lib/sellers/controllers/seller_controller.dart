import 'package:get/get.dart';
import 'package:samhori_account_app/sellers/models/seller.dart';
import 'package:samhori_account_app/sellers/repositories/seller_repository.dart';

class SellerController extends GetxController {
  final SellerRepository _repository = SellerRepository();
  final sellers = <Seller>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  List<Seller> get filteredSellers {
    if (searchQuery.value.isEmpty) return sellers;
    return sellers
        .where((s) => s.name.contains(searchQuery.value))
        .toList();
  }

  @override
  void onInit() {
    loadSellers();
    super.onInit();
  }

  Future<void> loadSellers() async {
    isLoading.value = true;
    try {
      sellers.value = await _repository.getAll();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addSeller(Seller item) async {
    await _repository.insert(item);
    await loadSellers();
  }

  Future<void> updateSeller(Seller item) async {
    await _repository.update(item);
    await loadSellers();
  }

  Future<void> deleteSeller(int id) async {
    await _repository.delete(id);
    await loadSellers();
  }
}
