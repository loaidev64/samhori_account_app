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

  static String _monthLabel(int year, int month) {
    final now = DateTime.now();
    if (year == now.year && month == now.month) {
      return 'الشهر الحالي';
    }
    final prevMonth = now.month == 1 ? 12 : now.month - 1;
    final prevYear = now.month == 1 ? now.year - 1 : now.year;
    if (year == prevYear && month == prevMonth) {
      return 'الشهر السابق';
    }
    return _months[month];
  }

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
                        _ExpandableSection(
                          title: 'المعاملات الشهرية',
                          children: [
                            _StatCard(
                              label: 'المصاريف العامة',
                              value: controller.stats.value!.generalCosts,
                              icon: Icons.money_off,
                              color: Colors.red,
                              description: 'مجموع المصاريف العامة المسجلة خلال هذا الشهر، مثل الإيجار والفواتير والقرطاسية. يتم حسابه بجمع جميع تكاليف المصاريف العامة التي تاريخها ضمن هذا الشهر.',
                            ),
                            _StatCard(
                              label: 'مدفوعات العملاء (مع الدفعات الأولى)',
                              value: controller.stats.value!.paymentsReceived,
                              icon: Icons.payments,
                              color: Colors.green,
                              description: 'إجمالي المبالغ التي دفعها العملاء خلال هذا الشهر، بما في ذلك الدفعات الأولى والدفعات اللاحقة. يتم حسابه بجمع جميع مدفوعات العملاء التي تاريخها ضمن هذا الشهر.',
                            ),
                            _StatCard(
                              label: 'مدفوعات البائعين',
                              value: controller.stats.value!.sellerPayments,
                              icon: Icons.payment,
                              color: Colors.red,
                              description: 'إجمالي المبالغ المدفوعة للبائعين خلال هذا الشهر. يتم حسابه بجمع جميع مدفوعات البائعين التي تاريخها ضمن هذا الشهر.',
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _ExpandableSection(
                          title: 'الأرصدة والكل',
                          children: [
                            _StatCard(
                              label: 'إجمالي أسعار الخدمات',
                              value: controller.stats.value!.totalServicesPrices,
                              icon: Icons.work,
                              color: Colors.blue,
                              description: 'القيمة الإجمالية لأسعار جميع الخدمات المسجلة حتى نهاية الشهر الحالي. إذا كان سعر الخدمة محدداً، يُحسب مباشرة. إذا كان السعر 0، يُحسب تلقائياً على أساس (التكاليف × (1 + نسبة الربح/100)).',
                            ),
                            _StatCard(
                              label: 'إجمالي مدفوعات العملاء',
                              value: controller.stats.value!.totalPaymentsReceived,
                              icon: Icons.account_balance_wallet,
                              color: Colors.green,
                              description: 'إجمالي جميع مدفوعات العملاء المتراكمة منذ بداية التسجيل حتى نهاية الشهر الحالي. يتم حسابه بجمع جميع مدفوعات العملاء التي تاريخها قبل نهاية الشهر الحالي.',
                            ),
                            _StatCard(
                              label: 'المتبقي على الخدمات',
                              value: controller.stats.value!.remainingServices,
                              icon: Icons.pending,
                              color: controller.stats.value!.remainingServices > 0
                                  ? Colors.red
                                  : Colors.green,
                              description: 'المبلغ المتبقي الذي يجب على العملاء دفعه مقابل الخدمات. يتم حسابه بطرح إجمالي مدفوعات العملاء من إجمالي أسعار الخدمات. إذا كان الرقم موجباً، فهناك مبالغ مستحقة على العملاء.',
                            ),
                            _StatCard(
                              label: 'إجمالي تكاليف البائعين',
                              value: controller.stats.value!.totalServiceCosts,
                              icon: Icons.build,
                              color: Colors.orange,
                              description: 'القيمة الإجمالية لتكاليف البائعين على الخدمات المتراكمة حتى نهاية الشهر الحالي. يتم حسابه بجمع (الكمية × السعر) لجميع تكاليف الخدمات التي تاريخها قبل نهاية الشهر الحالي.',
                            ),
                            _StatCard(
                              label: 'إجمالي مدفوعات البائعين',
                              value: controller.stats.value!.totalSellerPayments,
                              icon: Icons.payment,
                              color: Colors.orange,
                              description: 'إجمالي المبالغ المدفوعة للبائعين منذ بداية التسجيل حتى نهاية الشهر الحالي. يتم حسابه بجمع جميع مدفوعات البائعين التي تاريخها قبل نهاية الشهر الحالي.',
                            ),
                            _StatCard(
                              label: 'المتبقي على البائعين',
                              value: controller.stats.value!.remainingSellers,
                              icon: Icons.pending_actions,
                              color: controller.stats.value!.remainingSellers > 0
                                  ? Colors.red
                                  : Colors.green,
                              description: 'المبلغ المتبقي الذي يجب دفعه للبائعين. يتم حسابه بطرح إجمالي مدفوعات البائعين من إجمالي تكاليف البائعين. إذا كان الرقم موجباً، فهناك مبالغ مستحقة للبائعين.',
                            ),
                          ],
                        ),
                        const SizedBox(height: 24),
                        _ExpandableSection(
                          title: 'الملخص الشهري',
                          children: [
                            _StatCard(
                              label: 'الأموال المستلمة هذا الشهر',
                              value: controller.stats.value!.moneyGot,
                              icon: Icons.arrow_downward,
                              color: Colors.green,
                              description: 'إجمالي الأموال التي تم استلامها هذا الشهر من العملاء. هذا هو نفس قيمة مدفوعات العملاء لهذا الشهر.',
                            ),
                            _StatCard(
                              label: 'الأموال المدفوعة هذا الشهر',
                              value: controller.stats.value!.moneyPaid,
                              icon: Icons.arrow_upward,
                              color: Colors.red,
                              description: 'إجمالي الأموال التي تم دفعها هذا الشهر. يتم حسابه بجمع المصاريف العامة ومدفوعات البائعين لهذا الشهر.',
                            ),
                            _StatCard(
                              label: 'النقد المتوفر معي',
                              value: controller.stats.value!.moneyShouldHave,
                              icon: Icons.account_balance,
                              color: controller.stats.value!.moneyShouldHave >= 0
                                  ? Colors.green
                                  : Colors.red,
                              description: 'صافي النقد الذي يفترض أن يكون متوفراً لديك. يتم حسابه بطرح إجمالي مدفوعات البائعين وإجمالي المصاريف العامة من إجمالي مدفوعات العملاء. هذا يمثل الرصيد النقدي النظري.',
                            ),
                          ],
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
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
      child: Row(
        children: [
          const Text('الشهر:', style: TextStyle(fontWeight: FontWeight.bold)),
          const SizedBox(width: 8),
          DropdownButton<int>(
            value: controller.selectedYear,
            items: controller.years.map<DropdownMenuItem<int>>((y) {
              return DropdownMenuItem<int>(value: y, child: Text('$y'));
            }).toList(),
            onChanged: (val) {
              if (val == null) return;
              controller.selectMonth(val, 1);
            },
          ),
          const SizedBox(width: 12),
          Expanded(
            child: DropdownButton<int>(
              value: controller.selectedMonth,
              isExpanded: true,
              items: List.generate(12, (i) => i + 1)
                  .map<DropdownMenuItem<int>>((m) {
                return DropdownMenuItem<int>(
                  value: m,
                  child: Text(_monthLabel(controller.selectedYear, m)),
                );
              }).toList(),
              onChanged: (val) {
                if (val == null) return;
                controller.selectMonth(controller.selectedYear, val);
              },
            ),
          ),
        ],
      ),
    );
  }
}

class _ExpandableSection extends StatefulWidget {
  final String title;
  final List<Widget> children;

  const _ExpandableSection({
    required this.title,
    required this.children,
  });

  @override
  State<_ExpandableSection> createState() => _ExpandableSectionState();
}

class _ExpandableSectionState extends State<_ExpandableSection> {
  bool _expanded = true;

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        InkWell(
          onTap: () {
            setState(() => _expanded = !_expanded);
          },
          borderRadius: BorderRadius.circular(8),
          child: Padding(
            padding: const EdgeInsets.symmetric(vertical: 4),
            child: Row(
              children: [
                Icon(
                  _expanded ? Icons.expand_less : Icons.expand_more,
                  size: 24,
                ),
                const SizedBox(width: 4),
                Text(
                  widget.title,
                  style: const TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 8),
        if (_expanded) ...widget.children,
      ],
    );
  }
}

class _StatCard extends StatefulWidget {
  final String label;
  final double value;
  final IconData icon;
  final Color color;
  final String description;

  const _StatCard({
    required this.label,
    required this.value,
    required this.icon,
    required this.color,
    required this.description,
  });

  @override
  State<_StatCard> createState() => _StatCardState();
}

class _StatCardState extends State<_StatCard> {
  bool _showDescription = false;

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: () {
          setState(() => _showDescription = !_showDescription);
        },
        borderRadius: BorderRadius.circular(12),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Container(
                    width: 40,
                    height: 40,
                    decoration: BoxDecoration(
                      color: _withAlpha(widget.color, 30),
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: Icon(widget.icon, color: widget.color, size: 22),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      widget.label,
                      style: const TextStyle(fontSize: 15),
                    ),
                  ),
                  Text(
                    '\$${widget.value.toStringAsFixed(2)}',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: widget.color,
                    ),
                  ),
                ],
              ),
              if (_showDescription)
                Padding(
                  padding: const EdgeInsets.only(top: 10),
                  child: Text(
                    widget.description,
                    style: TextStyle(
                      fontSize: 13,
                      color: Colors.grey.shade600,
                      height: 1.4,
                    ),
                  ),
                ),
            ],
          ),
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
