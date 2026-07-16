import 'package:get/get.dart';
import 'package:samhori_account_app/core/services/telegram_service.dart';
import 'package:samhori_account_app/general_costs/models/general_cost.dart';
import 'package:samhori_account_app/general_costs/repositories/general_costs_repository.dart';

class GeneralCostsController extends GetxController {
  final GeneralCostsRepository _repository = GeneralCostsRepository();
  late final TelegramService _telegram;
  final costs = <GeneralCost>[].obs;
  final distinctNames = <String>[].obs;
  final isLoading = false.obs;
  final searchQuery = ''.obs;

  List<GeneralCost> get filteredCosts {
    if (searchQuery.value.isEmpty) return costs;
    return costs
        .where((c) => c.name.contains(searchQuery.value))
        .toList();
  }

  @override
  void onInit() {
    _telegram = Get.find<TelegramService>();
    loadCosts();
    loadDistinctNames();
    super.onInit();
  }

  Future<void> loadCosts() async {
    isLoading.value = true;
    try {
      costs.value = await _repository.getAll();
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> loadDistinctNames() async {
    distinctNames.value = await _repository.getDistinctNames();
  }

  Future<void> addCost(GeneralCost item) async {
    await _repository.insert(item);
    await loadCosts();
    await loadDistinctNames();
    await _telegram.sendOrStore(
      '💰 مصروف جديد'
      '\nالاسم: ${item.name}'
      '\nالتكلفة: \$${item.cost.toStringAsFixed(2)}'
      '\nالتاريخ: ${item.createdAt.substring(0, 10)}'
      '${item.notes != null ? '\nملاحظات: ${item.notes}' : ''}',
    );
  }

  Future<void> updateCost(GeneralCost item) async {
    await _repository.update(item);
    await loadCosts();
    await loadDistinctNames();
    await _telegram.sendOrStore(
      '✏️ تعديل مصروف'
      '\nالاسم: ${item.name}'
      '\nالتكلفة: \$${item.cost.toStringAsFixed(2)}'
      '\nالتاريخ: ${item.createdAt.substring(0, 10)}'
      '${item.notes != null ? '\nملاحظات: ${item.notes}' : ''}',
    );
  }

  Future<void> deleteCost(int id) async {
    final deleted = costs.firstWhereOrNull((c) => c.id == id);
    await _repository.delete(id);
    await loadCosts();
    await loadDistinctNames();
    if (deleted != null) {
      await _telegram.sendOrStore(
        '🗑 حذف مصروف'
        '\nالاسم: ${deleted.name}'
        '\nالتكلفة: \$${deleted.cost.toStringAsFixed(2)}'
        '\nالتاريخ: ${deleted.createdAt.substring(0, 10)}',
      );
    }
  }
}
