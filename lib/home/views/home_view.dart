import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/backup/controllers/backup_controller.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  static const List<_FeatureItem> _features = [
    _FeatureItem(
      title: 'العملاء',
      subtitle: 'إدارة حسابات العملاء',
      icon: Icons.people,
    ),
    _FeatureItem(
      title: 'البائعين',
      subtitle: 'إدارة حسابات البائعين',
      icon: Icons.store,
    ),
    _FeatureItem(
      title: 'البضاعة',
      subtitle: 'إدارة البضاعة والأسعار',
      icon: Icons.inventory_2,
    ),
    _FeatureItem(
      title: 'المصاريف العامة',
      subtitle: 'إدارة المصاريف العامة',
      icon: Icons.money,
    ),
    _FeatureItem(
      title: 'الإحصائيات الشهرية',
      subtitle: 'تحليل شهري للحسابات',
      icon: Icons.bar_chart,
    ),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('حسابات السمهوري'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          _BackupCard(),
          const SizedBox(height: 12),
          ..._features.map((feature) => Padding(
            padding: const EdgeInsets.only(bottom: 12),
            child: Card(
              child: ListTile(
                leading: Icon(feature.icon, size: 32),
                title: Text(
                  feature.title,
                  style: Theme.of(context).textTheme.titleMedium,
                ),
                subtitle: Text(feature.subtitle),
                trailing: const Icon(Icons.arrow_back_ios),
                onTap: () {
                  if (feature.title == 'العملاء') {
                    Get.toNamed('/customers');
                  } else if (feature.title == 'البائعين') {
                    Get.toNamed('/sellers');
                  } else if (feature.title == 'البضاعة') {
                    Get.toNamed('/materials');
                  } else if (feature.title == 'المصاريف العامة') {
                    Get.toNamed('/general-costs');
                  } else if (feature.title == 'الإحصائيات الشهرية') {
                    Get.toNamed('/monthly-stats');
                  }
                },
              ),
            ),
          )),
        ],
      ),
    );
  }
}

class _BackupCard extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final controller = Get.find<BackupController>();

    return Card(
      child: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                const Icon(Icons.cloud_upload, size: 28),
                const SizedBox(width: 8),
                Text(
                  'النسخ الاحتياطي',
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ],
            ),
            const SizedBox(height: 8),
            Obx(() {
              final time = controller.lastBackupTime.value;
              return Row(
                children: [
                  const Icon(Icons.access_time, size: 18),
                  const SizedBox(width: 4),
                  Text(
                    'آخر نسخة: $time',
                    style: Theme.of(context).textTheme.bodySmall?.copyWith(
                      color: time == 'لم يتم النسخ بعد'
                          ? Colors.orange
                          : null,
                    ),
                  ),
                ],
              );
            }),
            const SizedBox(height: 4),
            Obx(() {
              if (controller.isLoading.value) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(8.0),
                    child: SizedBox(
                      width: 24,
                      height: 24,
                      child: CircularProgressIndicator(strokeWidth: 2),
                    ),
                  ),
                );
              }
              return Row(
                children: [
                  TextButton.icon(
                    onPressed: controller.importBackup,
                    icon: const Icon(Icons.file_download, size: 20),
                    label: const Text('استيراد'),
                  ),
                  const Spacer(),
                  FilledButton.icon(
                    onPressed: controller.backupNow,
                    icon: const Icon(Icons.cloud_upload, size: 20),
                    label: const Text('نسخ الآن'),
                  ),
                ],
              );
            }),
          ],
        ),
      ),
    );
  }
}

class _FeatureItem {
  final String title;
  final String subtitle;
  final IconData icon;

  const _FeatureItem({
    required this.title,
    required this.subtitle,
    required this.icon,
  });
}
