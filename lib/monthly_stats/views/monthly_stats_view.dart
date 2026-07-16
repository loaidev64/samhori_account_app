import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:samhori_account_app/monthly_stats/controllers/monthly_stats_controller.dart';

class MonthlyStatsView extends StatelessWidget {
  const MonthlyStatsView({super.key});

  static const _months = [
    '',
    'يناير',
    'فبراير',
    'مارس',
    'أبريل',
    'مايو',
    'يونيو',
    'يوليو',
    'أغسطس',
    'سبتمبر',
    'أكتوبر',
    'نوفمبر',
    'ديسمبر',
  ];

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<MonthlyStatsController>();

    return Scaffold(
      appBar: AppBar(
        title: const Text('الإحصائيات الشهرية'),
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.stats.value == null) {
          return const Center(child: CircularProgressIndicator());
        }

        return Column(
          children: [
            _buildMonthSelector(context, controller),
            const Divider(height: 1),
            Expanded(
              child: controller.stats.value == null
                  ? const Center(child: Text('لا توجد بيانات'))
                  : ListView(
                      padding: const EdgeInsets.all(16),
                      children: [
                        _buildSectionHeader('المعاملات الشهرية'),
                        const SizedBox(height: 8),
                        _StatCard(
                          label: 'المصاريف العامة',
                          value: controller.stats.value!.generalCosts,
                          icon: Icons.money_off,
                          color: Colors.red,
                        ),
                        _StatCard(
                          label: 'مدفوعات العملاء (مع الدفعات الأولى)',
                          value: controller.stats.value!.paymentsReceived,
                          icon: Icons.payments,
                          color: Colors.green,
                        ),
                        _StatCard(
                          label: 'مدفوعات البائعين',
                          value: controller.stats.value!.sellerPayments,
                          icon: Icons.payment,
                          color: Colors.red,
                        ),
                        const SizedBox(height: 24),
                        _buildSectionHeader('الأرصدة والكل'),
                        const SizedBox(height: 8),
                        _StatCard(
                          label: 'إجمالي أسعار الخدمات',
                          value: controller.stats.value!.totalServicesPrices,
                          icon: Icons.work,
                          color: Colors.blue,
                        ),
                        _StatCard(
                          label: 'إجمالي مدفوعات العملاء',
                          value: controller.stats.value!.totalPaymentsReceived,
                          icon: Icons.account_balance_wallet,
                          color: Colors.green,
                        ),
                        _StatCard(
                          label: 'المتبقي على الخدمات',
                          value: controller.stats.value!.remainingServices,
                          icon: Icons.pending,
                          color: controller.stats.value!.remainingServices > 0
                              ? Colors.red
                              : Colors.green,
                        ),
                        _StatCard(
                          label: 'إجمالي تكاليف البائعين',
                          value: controller.stats.value!.totalServiceCosts,
                          icon: Icons.build,
                          color: Colors.orange,
                        ),
                        _StatCard(
                          label: 'إجمالي مدفوعات البائعين',
                          value: controller.stats.value!.totalSellerPayments,
                          icon: Icons.payment,
                          color: Colors.orange,
                        ),
                        _StatCard(
                          label: 'المتبقي على البائعين',
                          value: controller.stats.value!.remainingSellers,
                          icon: Icons.pending_actions,
                          color: controller.stats.value!.remainingSellers > 0
                              ? Colors.red
                              : Colors.green,
                        ),
                        const SizedBox(height: 24),
                        _buildSectionHeader('الملخص الشهري'),
                        const SizedBox(height: 8),
                        _StatCard(
                          label: 'الأموال المستلمة هذا الشهر',
                          value: controller.stats.value!.moneyGot,
                          icon: Icons.arrow_downward,
                          color: Colors.green,
                        ),
                        _StatCard(
                          label: 'الأموال المدفوعة هذا الشهر',
                          value: controller.stats.value!.moneyPaid,
                          icon: Icons.arrow_upward,
                          color: Colors.red,
                        ),
                        _StatCard(
                          label: 'النقد المتوفر معي',
                          value: controller.stats.value!.moneyShouldHave,
                          icon: Icons.account_balance,
                          color: controller.stats.value!.moneyShouldHave >= 0
                              ? Colors.green
                              : Colors.red,
                        ),
                      ],
                    ),
            ),
          ],
        );
      }),
    );
  }

  Widget _buildMonthSelector(
    BuildContext context,
    MonthlyStatsController controller,
  ) {
    final years = controller.years;
    final availableForYear = controller.availableMonths
        .where((m) => m['year'] == controller.selectedYear)
        .map((m) => m['month']!)
        .toList();

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('الشهر:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: controller.selectedYear,
            items: years.map<DropdownMenuItem<int>>((y) {
              return DropdownMenuItem<int>(value: y, child: Text('$y'));
            }).toList(),
            onChanged: (val) {
              if (val == null) return;
              final months = controller.availableMonths
                  .where((m) => m['year'] == val)
                  .toList();
              controller.selectMonth(
                val,
                months.isNotEmpty ? months.first['month']! : 1,
              );
            },
          ),
          const SizedBox(width: 12),
          DropdownButton<int>(
            value: controller.selectedMonth,
            items: availableForYear.map<DropdownMenuItem<int>>((m) {
              return DropdownMenuItem<int>(value: m, child: Text(_months[m]));
            }).toList(),
            onChanged: (val) {
              if (val == null) return;
              controller.selectMonth(controller.selectedYear, val);
            },
          ),
        ],
      ),
    );
  }

  Widget _buildSectionHeader(String title) {
    return Text(
      title,
      style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
    );
  }
}

class _StatCard extends StatelessWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: _withAlpha(color, 30),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: color, size: 22),
            ),
            const SizedBox(width: 12),
            Expanded(child: Text(label, style: const TextStyle(fontSize: 15))),
            Text(
              '\$${value.toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.bold,
                color: color,
              ),
            ),
          ],
        ),
      ),
    );
  }

  static Color _withAlpha(Color color, int alpha) {
    return Color.fromARGB(
      alpha,
      (color.r * 255).round(),
      (color.g * 255).round(),
      (color.b * 255).round(),
    );
  }
}
