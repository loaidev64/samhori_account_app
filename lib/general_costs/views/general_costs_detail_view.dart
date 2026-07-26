import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/general_costs/controllers/general_costs_controller.dart';
import 'package:samhori_account_app/general_costs/models/general_cost.dart';

class GeneralCostsDetailView extends StatefulWidget {
  final GeneralCost item;
  const GeneralCostsDetailView({super.key, required this.item});

  @override
  State<GeneralCostsDetailView> createState() => _GeneralCostsDetailViewState();
}

class _GeneralCostsDetailViewState extends State<GeneralCostsDetailView> {
  bool _isEditing = false;
  late GeneralCost _currentItem;
  late TextEditingController _nameController;
  late TextEditingController _notesController;
  late TextEditingController _costController;
  final _editFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
    _initControllers();
  }

  void _initControllers() {
    _nameController = TextEditingController(text: _currentItem.name);
    _notesController = TextEditingController(text: _currentItem.notes ?? '');
    _costController = TextEditingController(text: _currentItem.cost.toString());
  }

  @override
  void dispose() {
    _nameController.dispose();
    _notesController.dispose();
    _costController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<GeneralCostsController>();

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
        _detailRow('ملاحظات', _currentItem.notes ?? '—'),
        const SizedBox(height: 16),
        _detailRow('التكلفة', '\$${_currentItem.cost.toStringAsFixed(2)}'),
        const SizedBox(height: 16),
        _detailRow('تاريخ الإنشاء', _currentItem.createdAt.substring(0, 10)),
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
            controller: _notesController,
            decoration: const InputDecoration(
              labelText: 'ملاحظات (اختياري)',
              border: OutlineInputBorder(),
            ),
            maxLines: 3,
          ),
          const SizedBox(height: 12),
          TextFormField(
            controller: _costController,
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
        _notesController.text = _currentItem.notes ?? '';
        _costController.text = _currentItem.cost.toString();
      }
    });
  }

  Future<void> _saveEdit(BuildContext context) async {
    if (!_editFormKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final cost = double.tryParse(_costController.text.trim())!;
    final notes = _notesController.text.trim();
    final updated = _currentItem.copyWith(
      name: name,
      notes: notes.isNotEmpty ? notes : null,
      cost: cost,
    );

    final controller = Get.find<GeneralCostsController>();
    await controller.updateCost(updated);

    if (!mounted) return;
    setState(() {
      _currentItem = updated;
      _isEditing = false;
    });
  }

  void _confirmDelete(BuildContext context, GeneralCostsController controller) {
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
                controller.deleteCost(_currentItem.id!);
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
