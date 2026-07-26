import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/materials/controllers/material_controller.dart';
import 'package:samhori_account_app/materials/models/material.dart';
import 'package:samhori_account_app/materials/views/material_detail_view.dart';

class MaterialListView extends StatelessWidget {
  const MaterialListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MaterialController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('البضاعة'),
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
              final items = controller.filteredMaterials;
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    controller.searchQuery.value.isNotEmpty
                        ? 'لا توجد نتائج'
                        : 'لا توجد بضاعة بعد\nاضغط على الزر أدناه لإضافة بضاعة',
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
                        '\$${item.price.toStringAsFixed(2)}',
                        style: TextStyle(
                          color:
                              Theme.of(context).colorScheme.primary,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      trailing: const Icon(Icons.arrow_back_ios),
                      onTap: () {
                        Get.to(
                            () => MaterialDetailView(item: item));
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

  void _showAddDialog(BuildContext context, MaterialController controller) {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final priceController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة بضاعة جديدة'),
          content: SingleChildScrollView(
            child: Form(
              key: formKey,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  TextFormField(
                    controller: nameController,
                    decoration: const InputDecoration(
                      labelText: 'الاسم',
                      border: OutlineInputBorder(),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'الرجاء إدخال الاسم' : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: descController,
                    decoration: const InputDecoration(
                      labelText: 'الوصف (اختياري)',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: priceController,
                    decoration: const InputDecoration(
                      labelText: 'السعر',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'الرجاء إدخال السعر';
                      final val = double.tryParse(v.trim());
                      if (val == null || val <= 0) return 'الرجاء إدخال سعر صحيح';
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
                final price = double.tryParse(priceController.text.trim())!;
                final desc = descController.text.trim();
                controller.addMaterial(
                  MaterialItem(
                    name: name,
                    description: desc.isNotEmpty ? desc : null,
                    price: price,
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
