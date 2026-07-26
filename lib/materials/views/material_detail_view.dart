import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/materials/controllers/material_controller.dart';
import 'package:samhori_account_app/materials/models/material.dart';

class MaterialDetailView extends StatefulWidget {
  final MaterialItem item;
  const MaterialDetailView({super.key, required this.item});

  @override
  State<MaterialDetailView> createState() => _MaterialDetailViewState();
}

class _MaterialDetailViewState extends State<MaterialDetailView> {
  bool _isEditing = false;
  late MaterialItem _currentItem;
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  final _editFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
    _initControllers();
  }

  void _initControllers() {
    _nameController = TextEditingController(text: _currentItem.name);
    _descController = TextEditingController(text: _currentItem.description ?? '');
    _priceController = TextEditingController(text: _currentItem.price.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MaterialController>();

    return Scaffold(
      appBar: AppBar(
        title: Text(_currentItem.name),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        actions: [
          IconButton(
            icon: Icon(_isEditing ? Icons.close : Icons.edit),
            tooltip: _isEditing ? 'إلغاء' : 'تعديل',
            onPressed: _toggleEdit,
          ),
          if (!_isEditing)
            IconButton(
              icon: const Icon(Icons.delete, color: Colors.red),
              tooltip: 'حذف',
              onPressed: () => _confirmDelete(context, controller),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _isEditing ? _buildEditForm() : _buildView(),
      ),
    );
  }

  Widget _buildView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailRow('الاسم', _currentItem.name),
        const SizedBox(height: 16),
        _detailRow('الوصف', _currentItem.description ?? '—'),
        const SizedBox(height: 16),
        _detailRow('السعر', '\$${_currentItem.price.toStringAsFixed(2)}'),
      ],
    );
  }

  Widget _buildEditForm() {
    return Form(
      key: _editFormKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          TextFormField(
            controller: _nameController,
            decoration: const InputDecoration(
              labelText: 'الاسم',
              border: OutlineInputBorder(),
            ),
            validator: (v) =>
                (v == null || v.trim().isEmpty) ? 'الرجاء إدخال الاسم' : null,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _descController,
            decoration: const InputDecoration(
              labelText: 'الوصف (اختياري)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _priceController,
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
          const SizedBox(height: 24),
          FilledButton.icon(
            onPressed: () => _saveEdit(context),
            icon: const Icon(Icons.save),
            label: const Text('حفظ التعديلات'),
          ),
        ],
      ),
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (_isEditing) {
        _nameController.text = _currentItem.name;
        _descController.text = _currentItem.description ?? '';
        _priceController.text = _currentItem.price.toString();
      }
    });
  }

  Future<void> _saveEdit(BuildContext context) async {
    if (!_editFormKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final price = double.tryParse(_priceController.text.trim())!;
    final desc = _descController.text.trim();
    final updated = _currentItem.copyWith(
      name: name,
      description: desc.isNotEmpty ? desc : null,
      price: price,
    );

    final controller = Get.find<MaterialController>();
    await controller.updateMaterial(updated);

    if (!mounted) return;
    setState(() {
      _currentItem = updated;
      _isEditing = false;
    });
  }

  void _confirmDelete(BuildContext context, MaterialController controller) {
    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('تأكيد الحذف'),
          content: Text('هل أنت متأكد من حذف "${_currentItem.name}"؟'),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(backgroundColor: Colors.red),
              onPressed: () {
                controller.deleteMaterial(_currentItem.id!);
                Get.back();
                Get.back();
              },
              child: const Text('حذف'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _detailRow(String label, String value) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: const TextStyle(fontSize: 14, color: Colors.grey, fontWeight: FontWeight.w500)),
        const SizedBox(height: 4),
        Text(value, style: const TextStyle(fontSize: 18)),
      ],
    );
  }
}
