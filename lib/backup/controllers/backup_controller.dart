import 'package:flutter/material.dart';
import 'package:file_picker/file_picker.dart';
import 'package:get/get.dart';

import 'package:samhori_account_app/backup/services/backup_service.dart';
import 'package:samhori_account_app/customers/controllers/customer_controller.dart';
import 'package:samhori_account_app/materials/controllers/material_controller.dart';
import 'package:samhori_account_app/sellers/controllers/seller_controller.dart';
import 'package:samhori_account_app/general_costs/controllers/general_costs_controller.dart';
import 'package:samhori_account_app/monthly_stats/controllers/monthly_stats_controller.dart';

class BackupController extends GetxController {
  final BackupService _backupService = BackupService();

  final RxString lastBackupTime = 'لم يتم النسخ بعد'.obs;
  final RxBool isLoading = false.obs;

  @override
  void onInit() {
    super.onInit();
    debugPrint('[BackupController] onInit');
    loadLastBackupTime();
  }

  Future<void> loadLastBackupTime() async {
    debugPrint('[BackupController] loadLastBackupTime');
    final time = await _backupService.getLastBackupTime();
    debugPrint('[BackupController] loadLastBackupTime: raw=$time');
    if (time != null) {
      lastBackupTime.value = _formatDateTime(DateTime.parse(time));
      debugPrint('[BackupController] loadLastBackupTime: formatted=${lastBackupTime.value}');
    } else {
      debugPrint('[BackupController] loadLastBackupTime: no backup yet');
    }
  }

  String _formatDateTime(DateTime dt) {
    final day = dt.day.toString().padLeft(2, '0');
    final month = dt.month.toString().padLeft(2, '0');
    final year = dt.year.toString();
    final hour = dt.hour.toString().padLeft(2, '0');
    final minute = dt.minute.toString().padLeft(2, '0');
    return '$year/$month/$day $hour:$minute';
  }

  Future<void> backupNow() async {
    debugPrint('[BackupController] backupNow: called, isLoading=${isLoading.value}');
    if (isLoading.value) {
      debugPrint('[BackupController] backupNow: already in progress, skipping');
      return;
    }
    isLoading.value = true;
    debugPrint('[BackupController] backupNow: isLoading set to true');

    try {
      debugPrint('[BackupController] backupNow: calling performBackup...');
      final success = await _backupService.performBackup();
      debugPrint('[BackupController] backupNow: performBackup returned success=$success');
      if (success) {
        Get.snackbar(
          'تم بنجاح',
          'تم عمل النسخة الاحتياطية وإرسالها إلى تيليجرام',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.green.shade100,
          duration: const Duration(seconds: 3),
        );
        await loadLastBackupTime();
      } else {
        Get.snackbar(
          'خطأ',
          'فشل إرسال النسخة الاحتياطية إلى تيليجرام، حاول مرة أخرى',
          snackPosition: SnackPosition.BOTTOM,
          backgroundColor: Colors.red.shade100,
          duration: const Duration(seconds: 3),
        );
      }
    } catch (e) {
      debugPrint('[BackupController] backupNow: EXCEPTION: $e');
      debugPrint('[BackupController] backupNow: stack trace: ${StackTrace.current}');
      Get.snackbar(
        'خطأ',
        'فشل عمل النسخة الاحتياطية: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        duration: const Duration(seconds: 3),
      );
    } finally {
      isLoading.value = false;
      debugPrint('[BackupController] backupNow: isLoading set to false');
    }
  }

  Future<void> importBackup() async {
    debugPrint('[BackupController] importBackup: called, isLoading=${isLoading.value}');
    if (isLoading.value) return;

    final confirmed = await Get.defaultDialog<bool>(
      title: 'تأكيد الاستيراد',
      middleText: 'سيؤدي هذا إلى حذف جميع البيانات الحالية واستبدالها بالبيانات من الملف.\n\nهل أنت متأكد؟',
      textConfirm: 'نعم، استيراد',
      textCancel: 'إلغاء',
      confirmTextColor: Colors.white,
      onConfirm: () => Get.back(result: true),
      onCancel: () => Get.back(result: false),
    );

    debugPrint('[BackupController] importBackup: confirmed=$confirmed');
    if (confirmed != true) return;

    final result = await FilePicker.platform.pickFiles(
      type: FileType.any,
    );

    if (result == null || result.files.isEmpty) {
      debugPrint('[BackupController] importBackup: no file selected');
      return;
    }
    final filePath = result.files.single.path;
    debugPrint('[BackupController] importBackup: picked file=$filePath');
    if (filePath == null) return;

    isLoading.value = true;
    debugPrint('[BackupController] importBackup: isLoading set to true');

    try {
      debugPrint('[BackupController] importBackup: calling importFromEncryptedFile...');
      final count = await _backupService.importFromEncryptedFile(filePath);
      debugPrint('[BackupController] importBackup: imported $count records');

      _reloadAllControllers();

      Get.snackbar(
        'تم بنجاح',
        'تم استيراد $count سجل بنجاح',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.green.shade100,
        duration: const Duration(seconds: 3),
      );
    } catch (e) {
      debugPrint('[BackupController] importBackup: EXCEPTION: $e');
      debugPrint('[BackupController] importBackup: stack trace: ${StackTrace.current}');
      Get.snackbar(
        'خطأ',
        'فشل استيراد النسخة الاحتياطية: $e',
        snackPosition: SnackPosition.BOTTOM,
        backgroundColor: Colors.red.shade100,
        duration: const Duration(seconds: 5),
      );
    } finally {
      isLoading.value = false;
      debugPrint('[BackupController] importBackup: isLoading set to false');
    }
  }

  void _reloadAllControllers() {
    debugPrint('[BackupController] _reloadAllControllers');
    if (Get.isRegistered<CustomerController>()) {
      Get.find<CustomerController>().loadCustomers();
      debugPrint('[BackupController] reloaded CustomerController');
    }
    if (Get.isRegistered<MaterialController>()) {
      Get.find<MaterialController>().loadMaterials();
      debugPrint('[BackupController] reloaded MaterialController');
    }
    if (Get.isRegistered<SellerController>()) {
      Get.find<SellerController>().loadSellers();
      debugPrint('[BackupController] reloaded SellerController');
    }
    if (Get.isRegistered<GeneralCostsController>()) {
      Get.find<GeneralCostsController>().loadCosts();
      debugPrint('[BackupController] reloaded GeneralCostsController');
    }
    if (Get.isRegistered<MonthlyStatsController>()) {
      Get.find<MonthlyStatsController>().loadStats();
      debugPrint('[BackupController] reloaded MonthlyStatsController');
    }
  }
}
