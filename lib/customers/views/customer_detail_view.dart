import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/customers/controllers/attachment_controller.dart';
import 'package:samhori_account_app/customers/controllers/customer_controller.dart';
import 'package:samhori_account_app/customers/controllers/service_controller.dart';
import 'package:samhori_account_app/customers/models/attachment.dart';
import 'package:samhori_account_app/customers/models/customer.dart';
import 'package:samhori_account_app/customers/models/service.dart';
import 'package:samhori_account_app/customers/views/customer_stories_view.dart';
import 'package:samhori_account_app/customers/views/service_detail_view.dart';

class CustomerDetailView extends StatefulWidget {
  final Customer customer;

  const CustomerDetailView({super.key, required this.customer});

  @override
  State<CustomerDetailView> createState() => _CustomerDetailViewState();
}

class _CustomerDetailViewState extends State<CustomerDetailView> {
  bool _isEditing = false;
  late Customer _currentItem;
  late TextEditingController _nameController;
  late TextEditingController _addressController;
  late TextEditingController _notesController;
  late final AttachmentController _attachmentController;
  late final ServiceController _serviceController;
  final _editFormKey = GlobalKey<FormState>();

  @override
  void initState() {
    super.initState();
    _currentItem = widget.customer;
    _initControllers();
    _attachmentController = Get.find<AttachmentController>();
    _attachmentController.init(widget.customer.id!);
    _serviceController = Get.find<ServiceController>();
    _serviceController.init(widget.customer.id!);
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
    final controller = Get.find<CustomerController>();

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
        _detailRow('العنوان', _currentItem.address ?? '—'),
        const SizedBox(height: 16),
        _detailRow('ملاحظات', _currentItem.notes ?? '—'),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'المرفقات',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAttachmentOptions,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (_attachmentController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final attachments = _attachmentController.attachments;
          if (attachments.isEmpty) {
            return const Text(
              'لا توجد مرفقات',
              style: TextStyle(color: Colors.grey),
            );
          }
          return SizedBox(
            height: 100,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: attachments.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final attachment = attachments[index];
                return _StoryRing(
                  attachment: attachment,
                  onTap: () => _openStories(attachments, index),
                );
              },
            ),
          );
        }),
        const SizedBox(height: 24),
        const Divider(),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'الخدمات',
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
            ),
            const Spacer(),
            IconButton(
              icon: const Icon(Icons.add),
              onPressed: _showAddServiceDialog,
            ),
          ],
        ),
        const SizedBox(height: 12),
        Obx(() {
          if (_serviceController.isLoading.value) {
            return const Center(child: CircularProgressIndicator());
          }
          final services = _serviceController.services;
          if (services.isEmpty) {
            return const Text(
              'لا توجد خدمات',
              style: TextStyle(color: Colors.grey),
            );
          }
          return SizedBox(
            height: 120,
            child: ListView.separated(
              scrollDirection: Axis.horizontal,
              itemCount: services.length,
              separatorBuilder: (_, _) => const SizedBox(width: 12),
              itemBuilder: (context, index) {
                final service = services[index];
                return _ServiceCard(
                  service: service,
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (_) =>
                            ServiceDetailView(service: service),
                      ),
                    );
                  },
                );
              },
            ),
          );
        }),
      ],
    );
  }

  void _openStories(List<Attachment> attachments, int index) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => Directionality(
          textDirection: TextDirection.ltr,
          child: CustomerStoriesView(
            attachments: attachments,
            initialIndex: index,
          ),
        ),
      ),
    );
  }

  void _showAttachmentOptions() {
    Get.bottomSheet(
      Directionality(
        textDirection: TextDirection.rtl,
        child: Container(
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
          ),
          child: SafeArea(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const SizedBox(height: 8),
                Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: Colors.grey.shade300,
                    borderRadius: BorderRadius.circular(2),
                  ),
                ),
                const SizedBox(height: 8),
                ListTile(
                  leading: const Icon(Icons.photo_library),
                  title: const Text('معرض الصور'),
                  onTap: () {
                    Get.back();
                    _attachmentController.pickFromGallery();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.camera_alt),
                  title: const Text('كاميرا'),
                  onTap: () {
                    Get.back();
                    _attachmentController.pickFromCamera();
                  },
                ),
                ListTile(
                  leading: const Icon(Icons.videocam),
                  title: const Text('فيديو'),
                  onTap: () {
                    Get.back();
                    _attachmentController.pickVideo();
                  },
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _showAddServiceDialog() {
    final nameController = TextEditingController();
    final descController = TextEditingController();
    final paymentController = TextEditingController();
    final percentageController = TextEditingController(text: '40');
    final formKey = GlobalKey<FormState>();

    Get.dialog(
      Directionality(
        textDirection: TextDirection.rtl,
        child: AlertDialog(
          title: const Text('إضافة خدمة جديدة'),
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
                      labelText: 'الوصف',
                      border: OutlineInputBorder(),
                    ),
                    maxLines: 3,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: paymentController,
                    decoration: const InputDecoration(
                      labelText: 'الدفعة الأولى',
                      border: OutlineInputBorder(),
                      prefixText: '\$ ',
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'الرجاء إدخال الدفعة الأولى';
                      final val = double.tryParse(v.trim());
                      if (val == null || val <= 0) return 'الرجاء إدخال قيمة صحيحة';
                      return null;
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: percentageController,
                    decoration: const InputDecoration(
                      labelText: 'نسبة الربح (%)',
                      border: OutlineInputBorder(),
                    ),
                    keyboardType: TextInputType.number,
                    validator: (v) {
                      if (v == null || v.trim().isEmpty) return 'الرجاء إدخال النسبة';
                      final val = double.tryParse(v.trim());
                      if (val == null || val < 0 || val > 100) return 'الرجاء إدخال نسبة صحيحة (0-100)';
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
              onPressed: () async {
                if (!formKey.currentState!.validate()) return;
                final name = nameController.text.trim();
                final payment =
                    double.tryParse(paymentController.text.trim());
                final percentage = double.tryParse(percentageController.text.trim());
                final desc = descController.text.trim();
                await _serviceController.addService(
                  Service(
                    customerId: widget.customer.id!,
                    name: name,
                    description: desc.isNotEmpty ? desc : null,
                    percentage: percentage ?? 40,
                    createdAt: DateTime.now(),
                  ),
                  firstPayment: payment,
                );
                if (!mounted) return;
                Get.back();
              },
              child: const Text('حفظ'),
            ),
          ],
        ),
      ),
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

    final controller = Get.find<CustomerController>();
    await controller.updateCustomer(updated);

    if (!mounted) return;
    setState(() {
      _currentItem = updated;
      _isEditing = false;
    });
  }

  void _confirmDelete(BuildContext context, CustomerController controller) {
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
                controller.deleteCustomer(_currentItem.id!);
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
}

class _StoryRing extends StatelessWidget {
  final Attachment attachment;
  final VoidCallback onTap;

  const _StoryRing({required this.attachment, required this.onTap});

  @override
  Widget build(BuildContext context) {
    Widget preview;
    if (attachment.fileType == AttachmentType.video) {
      preview = const Icon(Icons.play_circle, size: 40, color: Colors.white);
    } else {
      preview = ClipRRect(
        borderRadius: BorderRadius.circular(30),
        child: Image.file(
          File(attachment.filePath),
          width: 60,
          height: 60,
          fit: BoxFit.cover,
          errorBuilder: (_, _, _) => const Icon(
            Icons.broken_image,
            size: 40,
            color: Colors.grey,
          ),
        ),
      );
    }

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 68,
        height: 68,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          border: Border.all(
            color: Theme.of(context).colorScheme.primary,
            width: 3,
          ),
        ),
        child: Center(
          child: preview,
        ),
      ),
    );
  }
}

class _ServiceCard extends StatelessWidget {
  final Service service;
  final VoidCallback onTap;

  const _ServiceCard({required this.service, required this.onTap});

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: 140,
        decoration: BoxDecoration(
          color: Theme.of(context).colorScheme.surfaceContainerHighest,
          borderRadius: BorderRadius.circular(12),
        ),
        padding: const EdgeInsets.all(12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Icon(
              Icons.miscellaneous_services,
              color: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(height: 8),
            Text(
              service.name,
              style: Theme.of(context).textTheme.titleSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
            ),
            const Spacer(),
            Text(
              '\$${(service.price ?? 0).toStringAsFixed(2)}',
              style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                    color: Theme.of(context).colorScheme.primary,
                    fontWeight: FontWeight.w600,
                  ),
            ),
          ],
        ),
      ),
    );
  }
}
