import 'package:flutter/material.dart';
import 'package:get/get.dart';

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
      body: ListView.separated(
        padding: const EdgeInsets.all(16),
        itemCount: _features.length,
        separatorBuilder: (context, index) => const SizedBox(height: 12),
        itemBuilder: (context, index) {
          final feature = _features[index];
          return Card(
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
          );
        },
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
