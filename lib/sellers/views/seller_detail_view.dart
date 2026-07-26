import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/customers/repositories/service_cost_repository.dart';
import 'package:samhori_account_app/sellers/controllers/seller_controller.dart';
import 'package:samhori_account_app/sellers/repositories/seller_payment_repository.dart';
import 'package:samhori_account_app/sellers/models/seller.dart';
import 'package:samhori_account_app/sellers/views/seller_customer_detail_view.dart';

class SellerDetailView extends StatefulWidget {
  final Seller item;
  const SellerDetailView({super.key, required this.item});

  @override
  State<SellerDetailView> createState() => _SellerDetailViewState();
}

class _SellerDetailViewState extends State<SellerDetailView> {
  bool _isEditing = false;
  late Seller _currentItem;
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _notesController;
  final _editFormKey = GlobalKey<FormState>();

  final ServiceCostRepository _costRepo = ServiceCostRepository();
  final SellerPaymentRepository _paymentRepo = SellerPaymentRepository();

  List<_CustomerSummary> _customers = [];
  double _totalCosts = 0;
  double _totalPaid = 0;
  bool _isLoadingCustomers = true;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.item;
    _initControllers();
    _loadCustomers();
  }

  Future<void> _loadCustomers() async {
    setState(() => _isLoadingCustomers = true);
    final customerMaps = await _paymentRepo.getCustomersBySeller(_currentItem.id!);
    final summaries = <_CustomerSummary>[];
    double totalCosts = 0;
    double totalPaid = 0;

    for (final map in customerMaps) {
      final cId = map['id'] as int;
      final cName = map['name'] as String;
      final costs = await _costRepo.getTotalForSellerAndCustomer(_currentItem.id!, cId);
      final paid = await _paymentRepo.getTotalForSeller(_currentItem.id!, customerId: cId);
      summaries.add(_CustomerSummary(id: cId, name: cName, costs: costs, paid: paid));
      totalCosts += costs;
      totalPaid += paid;
    }

    if (!mounted) return;
    setState(() {
      _customers = summaries;
      _totalCosts = totalCosts;
      _totalPaid = totalPaid;
      _isLoadingCustomers = false;
    });
  }

  void _initControllers() {
    _nameController = TextEditingController(text: _currentItem.name);
    _addressController = TextEditingController(text: _currentItem.address ?? '');
    _notesController = TextEditingController(text: _currentItem.notes ?? '');
  }

  @override
  void dispose() {
    _nameController.dispose();
    _addressController.dispose();
    _notesController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<SellerController>();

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
      bottomNavigationBar: _isEditing || _customers.isEmpty
          ? null
          : BottomAppBar(
              color: Theme.of(context).colorScheme.primaryContainer,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                child: Row(
                  children: [
                    _bottomItem('التكاليف', '\$${_totalCosts.toStringAsFixed(2)}'),
                    const Icon(Icons.remove, size: 20),
                    _bottomItem('المدفوعات', '\$${_totalPaid.toStringAsFixed(2)}'),
                    const Icon(Icons.arrow_forward, size: 20),
                    _bottomItem(
                      'المتبقي',
                      '\$${(_totalCosts - _totalPaid).toStringAsFixed(2)}',
                      isBold: true,
                      color: (_totalCosts - _totalPaid) > 0 ? Colors.red : Colors.green,
                    ),
                  ],
                ),
              ),
            ),
    );
  }

  Widget _buildView() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        _detailRow('الاسم', _currentItem.name),
        const SizedBox(height: 16),
        _detailRow('العنوان', _currentItem.address ?? '—'),
        const SizedBox(height: 16),
        _detailRow('ملاحظات', _currentItem.notes ?? '—'),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 8),
        Text(
          'العملاء',
          style: Theme.of(context).textTheme.titleMedium?.copyWith(
                fontWeight: FontWeight.bold,
              ),
        ),
        const SizedBox(height: 12),
        if (_isLoadingCustomers)
          const Center(child: CircularProgressIndicator())
        else if (_customers.isEmpty)
          const Text(
            'لا يوجد عملاء مرتبطين',
            style: TextStyle(color: Colors.grey),
          )
        else
          ..._customers.map((c) => Padding(
                padding: const EdgeInsets.only(bottom: 12),
                child: _CustomerCard(
                  summary: c,
                  onTap: () => Get.to(() => SellerCustomerDetailView(
                    sellerId: _currentItem.id!,
                    sellerName: _currentItem.name,
                    customerId: c.id,
                    customerName: c.name,
                  )),
                ),
              )),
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
            controller: _addressController,
            decoration: const InputDecoration(
              labelText: 'العنوان (اختياري)',
              border: OutlineInputBorder(),
            ),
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
        _addressController.text = _currentItem.address ?? '';
        _notesController.text = _currentItem.notes ?? '';
      }
    });
  }

  Future<void> _saveEdit(BuildContext context) async {
    if (!_editFormKey.currentState!.validate()) return;

    final name = _nameController.text.trim();
    final address = _addressController.text.trim();
    final notes = _notesController.text.trim();
    final updated = _currentItem.copyWith(
      name: name,
      address: address.isNotEmpty ? address : null,
      notes: notes.isNotEmpty ? notes : null,
    );

    final controller = Get.find<SellerController>();
    await controller.updateSeller(updated);

    if (!mounted) return;
    setState(() {
      _currentItem = updated;
      _isEditing = false;
    });
  }

  void _confirmDelete(BuildContext context, SellerController controller) {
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
                controller.deleteSeller(_currentItem.id!);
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

  Widget _bottomItem(String label, String value, {bool isBold = false, Color? color}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(label, style: const TextStyle(fontSize: 11, color: Colors.grey)),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}

class _CustomerSummary {
  final int id;
  final String name;
  final double costs;
  final double paid;

  const _CustomerSummary({
    required this.id,
    required this.name,
    required this.costs,
    required this.paid,
  });

  double get remaining => costs - paid;
}

class _CustomerCard extends StatelessWidget {
  final _CustomerSummary summary;
  final VoidCallback onTap;

  const _CustomerCard({required this.summary, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(summary.name, style: const TextStyle(fontWeight: FontWeight.bold)),
        subtitle: Text(
          'التكاليف: \$${summary.costs.toStringAsFixed(2)}  |  المدفوع: \$${summary.paid.toStringAsFixed(2)}',
        ),
        trailing: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text(
              '\$${summary.remaining.toStringAsFixed(2)}',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                color: summary.remaining > 0 ? Colors.red : Colors.green,
              ),
            ),
            const SizedBox(width: 4),
            const Icon(Icons.arrow_back_ios),
          ],
        ),
        onTap: onTap,
      ),
    );
  }
}
