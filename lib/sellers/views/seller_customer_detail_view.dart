import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/customers/models/service_cost.dart';
import 'package:samhori_account_app/sellers/controllers/seller_customer_controller.dart';
import 'package:samhori_account_app/sellers/models/seller_payment.dart';

class SellerCustomerDetailView extends StatefulWidget {
  final int sellerId;
  final String sellerName;
  final int customerId;
  final String customerName;

  const SellerCustomerDetailView({
    super.key,
    required this.sellerId,
    required this.sellerName,
    required this.customerId,
    required this.customerName,
  });

  @override
  State<SellerCustomerDetailView> createState() => _SellerCustomerDetailViewState();
}

class _SellerCustomerDetailViewState extends State<SellerCustomerDetailView> {
  late final SellerCustomerController _controller;

  @override
  void initState() {
    super.initState();
    _controller = Get.find<SellerCustomerController>();
    _controller.init(widget.sellerId, widget.customerId);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('${widget.customerName} — ${widget.sellerName}'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'التكاليف',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const SizedBox(height: 12),
            Obx(() {
              if (_controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final costs = _controller.costs;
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
                  return _SellerCostCard(cost: cost);
                },
              );
            }),
            const SizedBox(height: 12),
            Obx(() {
              if (_controller.costs.isEmpty) return const SizedBox.shrink();
              return Row(
                children: [
                  const Text(
                    'إجمالي التكاليف: ',
                    style: TextStyle(fontSize: 16, fontWeight: FontWeight.w500),
                  ),
                  Text(
                    '\$${_controller.totalCosts.value.toStringAsFixed(2)}',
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
              if (_controller.isLoading.value) {
                return const Center(child: CircularProgressIndicator());
              }
              final payments = _controller.payments;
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
                  return _SellerPaymentCard(
                    payment: payment,
                    onDelete: () => _controller.deletePayment(payment.id!),
                  );
                },
              );
            }),
          ],
        ),
      ),
      bottomNavigationBar: Obx(() {
        final costs = _controller.totalCosts.value;
        final paid = _controller.totalPaid.value;
        final net = costs - paid;
        return BottomAppBar(
          color: Theme.of(context).colorScheme.primaryContainer,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
            child: Row(
              children: [
                _bottomItem('التكاليف', '\$${costs.toStringAsFixed(2)}'),
                const Icon(Icons.remove, size: 20),
                _bottomItem('المدفوعات', '\$${paid.toStringAsFixed(2)}'),
                const Icon(Icons.arrow_forward, size: 20),
                _bottomItem(
                  'المتبقي',
                  '\$${net.toStringAsFixed(2)}',
                  isBold: true,
                  color: net > 0 ? Colors.red : Colors.green,
                ),
              ],
            ),
          ),
        );
      }),
    );
  }

  void _showAddPaymentDialog() {
    final amountController = TextEditingController();
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة دفعة جديدة'),
          content: Form(
            key: formKey,
            child: TextFormField(
              controller: amountController,
              decoration: const InputDecoration(
                labelText: 'المبلغ',
                border: OutlineInputBorder(),
                prefixText: '\$ ',
              ),
              keyboardType: TextInputType.number,
              autofocus: true,
              validator: (v) {
                if (v == null || v.trim().isEmpty) return 'الرجاء إدخال المبلغ';
                final val = double.tryParse(v.trim());
                if (val == null || val <= 0) return 'الرجاء إدخال مبلغ صحيح';
                return null;
              },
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
                final amount = double.tryParse(amountController.text.trim())!;
                _controller.addPayment(amount);
                Get.back();
              },
              child: const Text('إضافة'),
            ),
          ],
        ),
      ),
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

class _SellerCostCard extends StatelessWidget {
  final ServiceCost cost;

  const _SellerCostCard({required this.cost});

  @override
  Widget build(BuildContext context) {
    return Card(
      child: ListTile(
        title: Text(
          cost.serviceName ?? 'خدمة',
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        subtitle: Text(
          [
            if (cost.customerName != null) cost.customerName!,
            if (cost.materialName != null) cost.materialName!,
            if (cost.quantity != null && cost.price != null)
              '${cost.quantity} × \$${cost.price!.toStringAsFixed(2)} = \$${cost.subtotal.toStringAsFixed(2)}'
            else ...[
              if (cost.quantity != null) 'الكمية: ${cost.quantity}',
              if (cost.price != null) '\$${cost.price!.toStringAsFixed(2)}',
            ],
          ].join(' | '),
        ),
      ),
    );
  }
}

class _SellerPaymentCard extends StatelessWidget {
  final SellerPayment payment;
  final VoidCallback onDelete;

  const _SellerPaymentCard({required this.payment, required this.onDelete});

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
                      style: FilledButton.styleFrom(backgroundColor: Colors.red),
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
