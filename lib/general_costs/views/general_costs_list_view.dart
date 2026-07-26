import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/general_costs/controllers/general_costs_controller.dart';
import 'package:samhori_account_app/general_costs/models/general_cost.dart';
import 'package:samhori_account_app/general_costs/views/general_costs_detail_view.dart';

class GeneralCostsListView extends StatelessWidget {
  const GeneralCostsListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GeneralCostsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('المصاريف العامة'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(16, 16, 16, 0),
            child: TextField(
              decoration: InputDecoration(
                hintText: 'بحث...',
                prefixIcon: const Icon(Icons.search),
                border: const OutlineInputBorder(),
                suffixIcon: Obx(() =>
                    controller.searchQuery.value.isNotEmpty
                        ? IconButton(
                            icon: const Icon(Icons.clear),
                            onPressed: () =>
                                controller.searchQuery.value = '',
                          )
                        : const SizedBox.shrink()),
              ),
              onChanged: (v) => controller.searchQuery.value = v,
            ),
          ),
          Expanded(
            child: Obx(() {
              if (controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final items = controller.filteredCosts;
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    controller.searchQuery.value.isNotEmpty
                        ? 'لا توجد نتائج'
                        : 'لا توجد مصاريف بعد\nاضغط على الزر أدناه لإضافة مصروف',
                    textAlign: TextAlign.center,
                    style:
                        const TextStyle(fontSize: 16, color: Colors.grey),
                  ),
                );
              }
              return ListView.builder(
                padding: const EdgeInsets.all(16),
                itemCount: items.length,
                itemBuilder: (context, index) {
                  final item = items[index];
                  return Card(
                    margin: const EdgeInsets.only(bottom: 12),
                    child: ListTile(
                      title: Text(
                        item.name,
                        style:
                            Theme.of(context).textTheme.titleMedium,
                      ),
                      subtitle: Text(
                        '\$${item.cost.toStringAsFixed(2)} - ${item.createdAt.substring(0, 10)}',
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_back_ios),
                      onTap: () {
                        Get.to(
                            () => GeneralCostsDetailView(item: item));
                      },
                    ),
                  );
                },
              );
            }),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _showAddDialog(context, controller),
        child: const Icon(Icons.add),
      ),
    );
  }

  void _showAddDialog(BuildContext context, GeneralCostsController controller) {
    final nameController = TextEditingController();
    final notesController = TextEditingController();
    final costController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة مصروف جديد'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TypeAheadField<String>(
                    controller: nameController,
                    builder: (context, controller, focusNode) {
                      return TextFormField(
                        controller: controller,
                        focusNode: focusNode,
                        decoration: const InputDecoration(
                          labelText: 'الاسم',
                          border: OutlineInputBorder(),
                        ),
                        autofocus: true,
                        validator: (v) =>
                            (v == null || v.trim().isEmpty) ? 'الرجاء إدخال الاسم' : null,
                      );
                    },
                    suggestionsCallback: (pattern) async {
                      return controller.distinctNames
                          .where((n) => n.contains(pattern))
                          .toList();
                    },
                    itemBuilder: (context, name) {
                      return ListTile(
                        title: Text(name),
                      );
                    },
                    onSelected: (name) {
                      nameController.text = name;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: notesController,
                    decoration: const InputDecoration(
                      labelText: 'ملاحظات (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: costController,
                    decoration: const InputDecoration(
                      labelText: 'التكلفة',
                      border: OutlineInputBorder(),
                      prefixText: '\$ ',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'الرجاء إدخال التكلفة';
                      final val = double.tryParse(v.trim());
                      if (val == null || val <= 0) return 'الرجاء إدخال قيمة صحيحة';
                      return null;
                    },
                  ),
                ],
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (!formKey.currentState!.validate()) return;
                final name = nameController.text.trim();
                final cost = double.tryParse(costController.text.trim())!;
                final notes = notesController.text.trim();
                controller.addCost(
                  GeneralCost(
                    name: name,
                    notes: notes.isNotEmpty ? notes : null,
                    cost: cost,
                    createdAt: DateTime.now().toIso8601String(),
                  ),
                );
                Get.back();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
    );
  }
}
