import 'package:get/get.dart';
import 'package:samhori_account_app/materials/models/material.dart';
import 'package:samhori_account_app/materials/repositories/material_repository.dart';

class MaterialController extends GetxController {
  final MaterialRepository _repository = MaterialRepository();
  final materials = <MaterialItem>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  List<MaterialItem> get filteredMaterials {
    if (searchQuery.value.isEmpty) return materials;
    return materials
        .where((m) => m.name.contains(searchQuery.value))
        .toList();
  }

  @override
  void onInit() {
    loadMaterials();
    super.onInit();
  }

  Future<void> loadMaterials() async {
    isLoading.value = true;
    try {
      materials.value = await _repository.getAll();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> addMaterial(MaterialItem item) async {
    await _repository.insert(item);
    await loadMaterials();
  }

  Future<void> updateMaterial(MaterialItem item) async {
    await _repository.update(item);
    await loadMaterials();
  }

  Future<void> deleteMaterial(int id) async {
    await _repository.delete(id);
    await loadMaterials();
  }
}
