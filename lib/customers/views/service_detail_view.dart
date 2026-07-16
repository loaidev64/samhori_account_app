import 'package:flutter/material.dart';
import 'package:flutter_typeahead/flutter_typeahead.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/customers/controllers/payment_controller.dart';
import 'package:samhori_account_app/customers/controllers/service_controller.dart';
import 'package:samhori_account_app/customers/controllers/service_cost_controller.dart';
import 'package:samhori_account_app/customers/models/payment.dart';
import 'package:samhori_account_app/customers/models/service.dart';
import 'package:samhori_account_app/customers/models/service_cost.dart';
import 'package:samhori_account_app/materials/models/material.dart';
import 'package:samhori_account_app/sellers/models/seller.dart';

class ServiceDetailView extends StatefulWidget {
  final Service service;

  const ServiceDetailView({super.key, required this.service});

  @override
  State<ServiceDetailView> createState() => _ServiceDetailViewState();
}

class _ServiceDetailViewState extends State<ServiceDetailView> {
  bool _isEditing = false;
  late Service _currentItem;
  late TextEditingController _nameController;
  late TextEditingController _descController;
  late TextEditingController _priceController;
  late TextEditingController _firstPaymentController;
  late TextEditingController _percentageController;
  late final PaymentController _payController;
  late final ServiceCostController _costController;

  @override
  void initState() {
    super.initState();
    _currentItem = widget.service;
    _initControllers();
    _payController = Get.find<PaymentController>();
    _payController.init(_currentItem.id!);
    _costController = Get.find<ServiceCostController>();
    _costController.init(_currentItem.id!);
  }

  void _initControllers() {
    _nameController = TextEditingController(text: _currentItem.name);
    _descController = TextEditingController(text: _currentItem.description ?? '');
    _priceController = TextEditingController(
      text: _currentItem.price?.toStringAsFixed(2) ?? '',
    );
    _firstPaymentController = TextEditingController(
      text: _currentItem.firstPayment.toStringAsFixed(2),
    );
    _percentageController = TextEditingController(
      text: _currentItem.percentage.toStringAsFixed(0),
    );
  }

  @override
  void dispose() {
    _nameController.dispose();
    _descController.dispose();
    _priceController.dispose();
    _firstPaymentController.dispose();
    _percentageController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final serviceController = Get.find<ServiceController>();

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
              onPressed: () => _confirmDelete(context, serviceController),
            ),
        ],
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: _isEditing ? _buildEditForm() : _buildView(),
      ),
      bottomNavigationBar: _isEditing
          ? null
          : Obx(() {
              final effectivePrice = _costController.totalCosts.value *
                  (1 + _currentItem.percentage / 100);
              final totalPaid =
                  _currentItem.firstPayment + _payController.totalPaid.value;
              final remaining = effectivePrice - totalPaid;
              return BottomAppBar(
                color: Theme.of(context).colorScheme.primaryContainer,
                child: Padding(
                  padding:
                      const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                  child: Row(
                    children: [
                      _bottomItem(
                        'السعر',
                        '\$${effectivePrice.toStringAsFixed(2)}',
                      ),
                      const Icon(Icons.remove, size: 20),
                      _bottomItem(
                        'المدفوع',
                        '\$${totalPaid.toStringAsFixed(2)}',
                      ),
                      const Icon(Icons.arrow_forward, size: 20),
                      _bottomItem(
                        'المتبقي',
                        '\$${remaining.toStringAsFixed(2)}',
                        isBold: true,
                      ),
                    ],
                  ),
                ),
              );
            }),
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
            Obx(() {
              final effectivePrice = _costController.totalCosts.value *
                  (1 + _currentItem.percentage / 100);
              return _detailRow(
                'السعر',
                '\$${effectivePrice.toStringAsFixed(2)}',
              );
            }),
            const SizedBox(height: 16),
            _detailRow(
              'نسبة الربح',
              '${_currentItem.percentage.toStringAsFixed(0)}%',
            ),
            const SizedBox(height: 16),
            Obx(() {
              final margin = _costController.totalCosts.value *
                  _currentItem.percentage /
                  100;
              return _detailRow('المربح', '\$${margin.toStringAsFixed(2)}');
            }),
            const SizedBox(height: 16),
            _detailRow('الدفعة الأولى', '\$${_currentItem.firstPayment}'),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'المدفوعات',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _showAddPaymentDialog,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (_payController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final payments = _payController.payments;
              if (payments.isEmpty) {
                return const Text(
                  'لا توجد مدفوعات',
                  style: TextStyle(color: Colors.grey),
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: payments.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final payment = payments[index];
                  return _PaymentCard(
                    payment: payment,
                    onDelete: () => _payController.deletePayment(payment.id!),
                  );
                },
              );
            }),
            const SizedBox(height: 12),
            Obx(() {
              if (_payController.payments.isEmpty) return const SizedBox.shrink();
              return Row(
                children: [
                  const Text(
                    'إجمالي الدفعات: ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '\$${_payController.totalPaid.value.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 24),
            const Divider(),
            const SizedBox(height: 8),
            Row(
              children: [
                Text(
                  'التكاليف',
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const Spacer(),
                IconButton(
                  icon: const Icon(Icons.add),
                  onPressed: _showAddCostDialog,
                ),
              ],
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (_costController.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final costs = _costController.costs;
              if (costs.isEmpty) {
                return const Text(
                  'لا توجد تكاليف',
                  style: TextStyle(color: Colors.grey),
                );
              }
              return ListView.separated(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: costs.length,
                separatorBuilder: (_, _) => const SizedBox(height: 8),
                itemBuilder: (context, index) {
                  final cost = costs[index];
                  return _CostCard(
                    cost: cost,
                    onDelete: () => _costController.deleteCost(cost.id!),
                  );
                },
              );
            }),
            const SizedBox(height: 12),
            Obx(() {
              if (_costController.costs.isEmpty) return const SizedBox.shrink();
              return Row(
                children: [
                  const Text(
                    'إجمالي التكاليف: ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '\$${_costController.totalCosts.value.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
              color: Theme.of(context).colorScheme.primary,
                    ),
                  ),
                ],
              );
            }),
          ],
      );
  }

  void _showAddPaymentDialog() {
    final amountController = TextEditingController();

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة دفعة جديدة'),
          content: TextField(
            controller: amountController,
            decoration: const InputDecoration(
              labelText: 'المبلغ',
              border: OutlineInputBorder(),
              prefixText: '\$ ',
            ),
            keyboardType: TextInputType.number,
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text.trim());
                if (amount == null || amount <= 0) return;
                final effectivePrice = _costController.totalCosts.value *
                    (1 + _currentItem.percentage / 100);
                _payController.addPayment(
                  amount,
                  servicePrice: effectivePrice,
                  firstPayment: _currentItem.firstPayment,
                );
                Get.back();
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  void _showAddCostDialog() {
    final materialController = TextEditingController();
    final qtyController = TextEditingController();
    final priceController = TextEditingController();
    final sellerController = TextEditingController();
    int? selectedMaterialId;
    int? selectedSellerId;

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة تكلفة'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                TypeAheadField<MaterialItem>(
                  controller: materialController,
                  builder: (context, controller, focusNode) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: const InputDecoration(
                        labelText: 'المادة',
                        border: OutlineInputBorder(),
                      ),
                      autofocus: true,
                    );
                  },
                  suggestionsCallback: (pattern) async {
                    return _costController.allMaterials
                        .where((m) => m.name.contains(pattern))
                        .toList();
                  },
                  itemBuilder: (context, material) {
                    return ListTile(
                      title: Text(material.name),
                      subtitle: Text(
                          '\$${material.price.toStringAsFixed(2)}'),
                    );
                  },
                  onSelected: (material) {
                    materialController.text = material.name;
                    selectedMaterialId = material.id;
                    priceController.text =
                        material.price.toStringAsFixed(2);
                  },
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: qtyController,
                  decoration: const InputDecoration(
                    labelText: 'الكمية (اختياري)',
                    border: OutlineInputBorder(),
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TextField(
                  controller: priceController,
                  decoration: const InputDecoration(
                    labelText: 'السعر (اختياري عند تحديد الكمية)',
                    border: OutlineInputBorder(),
                    prefixText: '\$ ',
                  ),
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                TypeAheadField<Seller>(
                  controller: sellerController,
                  builder: (context, controller, focusNode) {
                    return TextField(
                      controller: controller,
                      focusNode: focusNode,
                      decoration: const InputDecoration(
                        labelText: 'البائع (اختياري)',
                        border: OutlineInputBorder(),
                      ),
                    );
                  },
                  suggestionsCallback: (pattern) async {
                    return _costController.allSellers
                        .where((s) => s.name.contains(pattern))
                        .toList();
                  },
                  itemBuilder: (context, seller) {
                    return ListTile(
                      title: Text(seller.name),
                    );
                  },
                  onSelected: (seller) {
                    sellerController.text = seller.name;
                    selectedSellerId = seller.id;
                  },
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Get.back(),
              child: const Text('إلغاء'),
            ),
            FilledButton(
              onPressed: () {
                if (selectedMaterialId == null) return;
                final qtyText = qtyController.text.trim();
                final priceText = priceController.text.trim();
                final quantity =
                    qtyText.isNotEmpty ? int.tryParse(qtyText) : null;
                final price =
                    priceText.isNotEmpty ? double.tryParse(priceText) : null;
                if (quantity == null && (price == null || price <= 0)) return;
                _costController.addCost(
                  selectedMaterialId,
                  quantity,
                  price,
                  selectedSellerId,
                );
                Get.back();
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildEditForm() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          controller: _nameController,
          decoration: const InputDecoration(
            labelText: 'الاسم',
            border: OutlineInputBorder(),
          ),
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _descController,
          decoration: const InputDecoration(
            labelText: 'الوصف',
            border: OutlineInputBorder(),
          ),
          maxLines: 3,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _priceController,
          decoration: const InputDecoration(
            labelText: 'السعر (اختياري)',
            border: OutlineInputBorder(),
            prefixText: '\$ ',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _firstPaymentController,
          decoration: const InputDecoration(
            labelText: 'الدفعة الأولى',
            border: OutlineInputBorder(),
            prefixText: '\$ ',
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 12),
        TextField(
          controller: _percentageController,
          decoration: const InputDecoration(
            labelText: 'نسبة الربح (%)',
            border: OutlineInputBorder(),
          ),
          keyboardType: TextInputType.number,
        ),
        const SizedBox(height: 24),
        FilledButton.icon(
          onPressed: () => _saveEdit(context),
          icon: const Icon(Icons.save),
          label: const Text('حفظ التعديلات'),
        ),
      ],
    );
  }

  void _toggleEdit() {
    setState(() {
      _isEditing = !_isEditing;
      if (_isEditing) {
        _nameController.text = _currentItem.name;
        _descController.text = _currentItem.description ?? '';
        _priceController.text =
            _currentItem.price?.toStringAsFixed(2) ?? '';
        _firstPaymentController.text =
            _currentItem.firstPayment.toStringAsFixed(2);
        _percentageController.text =
            _currentItem.percentage.toStringAsFixed(0);
      }
    });
  }

  Future<void> _saveEdit(BuildContext context) async {
    final name = _nameController.text.trim();
    if (name.isEmpty) return;

    final desc = _descController.text.trim();
    final price = double.tryParse(_priceController.text.trim());
    final firstPayment =
        double.tryParse(_firstPaymentController.text.trim());
    final percentage =
        double.tryParse(_percentageController.text.trim());
    if (firstPayment == null) return;

    final updated = _currentItem.copyWith(
      name: name,
      description: desc.isNotEmpty ? desc : null,
      price: price,
      firstPayment: firstPayment,
      percentage: percentage ?? 40,
    );

    final serviceController = Get.find<ServiceController>();
    await serviceController.updateService(updated);

    if (!mounted) return;
    setState(() {
      _currentItem = updated;
      _isEditing = false;
    });
  }

  void _confirmDelete(
      BuildContext context, ServiceController serviceController) {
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
                serviceController.deleteService(_currentItem.id!);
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
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: Colors.grey,
            fontWeight: FontWeight.w500,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: const TextStyle(fontSize: 18),
        ),
      ],
    );
  }

  Widget _bottomItem(String label, String value, {bool isBold = false}) {
    return Expanded(
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            label,
            style: const TextStyle(fontSize: 11, color: Colors.grey),
          ),
          Text(
            value,
            style: TextStyle(
              fontSize: 14,
              fontWeight: isBold ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}

class _CostCard extends StatelessWidget {
  final ServiceCost cost;
  final VoidCallback onDelete;

  const _CostCard({required this.cost, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          cost.materialName ?? 'مادة محذوفة',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            color: cost.materialName == null ? Colors.grey : null,
          ),
        ),
        subtitle: Text(_subtitle()),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () {
            Get.dialog(
              Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  title: const Text('تأكيد الحذف'),
                  content: const Text('هل تريد حذف هذه التكلفة؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        onDelete();
                        Get.back();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('حذف'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _subtitle() {
    final parts = <String>[];
    if (cost.quantity != null && cost.price != null) {
      final subtotal = cost.quantity! * cost.price!;
      parts.add(
          '${cost.quantity} × \$${cost.price!.toStringAsFixed(2)} = \$${subtotal.toStringAsFixed(2)}');
    } else {
      if (cost.quantity != null) {
        parts.add('الكمية: ${cost.quantity}');
      }
      if (cost.price != null) {
        parts.add('\$${cost.price!.toStringAsFixed(2)}');
      }
    }
    if (cost.sellerName != null && cost.sellerName!.isNotEmpty) {
      parts.add('البائع: ${cost.sellerName}');
    }
    return parts.join(' | ');
  }
}

class _PaymentCard extends StatelessWidget {
  final Payment payment;
  final VoidCallback onDelete;

  const _PaymentCard({required this.payment, required this.onDelete});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          '\$${payment.amount.toStringAsFixed(2)}',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(_formatDate(payment.createdAt)),
        trailing: IconButton(
          icon: const Icon(Icons.delete_outline, color: Colors.red),
          onPressed: () {
            Get.dialog(
              Directionality(
                textDirection: TextDirection.rtl,
                child: AlertDialog(
                  title: const Text('تأكيد الحذف'),
                  content: const Text('هل تريد حذف هذه الدفعة؟'),
                  actions: [
                    TextButton(
                      onPressed: () => Get.back(),
                      child: const Text('إلغاء'),
                    ),
                    FilledButton(
                      onPressed: () {
                        onDelete();
                        Get.back();
                      },
                      style: FilledButton.styleFrom(
                        backgroundColor: Colors.red,
                      ),
                      child: const Text('حذف'),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.year}/${date.month.toString().padLeft(2, '0')}/${date.day.toString().padLeft(2, '0')}';
  }
}
