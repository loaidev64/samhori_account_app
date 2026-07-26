import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/sellers/controllers/seller_controller.dart';
import 'package:samhori_account_app/sellers/models/seller.dart';
import 'package:samhori_account_app/sellers/views/seller_detail_view.dart';

class SellerListView extends StatelessWidget {
  const SellerListView({super.key});

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('البائعين'),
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
              final items = controller.filteredSellers;
              if (items.isEmpty) {
                return Center(
                  child: Text(
                    controller.searchQuery.value.isNotEmpty
                        ? 'لا توجد نتائج'
                        : 'لا يوجد بائعين بعد\nاضغط على الزر أدناه لإضافة بائع',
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
                      subtitle: item.address != null &&
                              item.address!.isNotEmpty
                          ? Text(item.address!)
                          : null,
                      trailing: const Icon(Icons.arrow_back_ios),
                      onTap: () {
                        Get.to(() => SellerDetailView(item: item));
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

  void _showAddDialog(BuildContext context, SellerController controller) {
    final nameController = TextEditingController();
    final addressController = TextEditingController();
    final notesController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة بائع جديد'),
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
                    controller: addressController,
                    decoration: const InputDecoration(
                      labelText: 'العنوان (اختياري)',
                      border: OutlineInputBorder(),
                    ),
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
                final address = addressController.text.trim();
                final notes = notesController.text.trim();
                controller.addSeller(
                  Seller(
                    name: name,
                    address: address.isNotEmpty ? address : null,
                    notes: notes.isNotEmpty ? notes : null,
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
