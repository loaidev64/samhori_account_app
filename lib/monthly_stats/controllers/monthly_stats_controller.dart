import 'package:get/get.dart';
import 'package:samhori_account_app/monthly_stats/models/monthly_stats.dart';
import 'package:samhori_account_app/monthly_stats/repositories/stats_repository.dart';

class MonthlyStatsController extends GetxController {
  final StatsRepository _repository = StatsRepository();

  final stats = Rx<MonthlyStats?>(null);
  final isLoading = false.obs;
  final availableMonths = <Map<String, dynamic>>[].obs;

  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  List<int> get years {
    final set = <int>{};
    for (final m in availableMonths) {
      set.add(m['year']!);
    }
    if (set.isEmpty) set.add(DateTime.now().year);
    final list = set.toList()..sort((a, b) => b.compareTo(a));
    return list;
  }

  @override
  void onInit() {
    super.onInit();
    loadAvailableMonths();
  }

  Future<void> loadAvailableMonths() async {
    final months = await _repository.getAvailableMonths();
    availableMonths.value = months;

    if (months.isNotEmpty) {
      selectedYear = months.first['year']!;
      selectedMonth = months.first['month']!;
    }

    await loadStats();
  }

  Future<void> loadStats() async {
    isLoading.value = true;
    try {
      stats.value =
          await _repository.getMonthlyStats(selectedYear, selectedMonth);
    } finally {
      isLoading.value = false;
    }
  }

  void selectMonth(int year, int month) {
    selectedYear = year;
    selectedMonth = month;
    loadStats();
  }

  String get monthLabel {
    const months = [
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
    return '${months[selectedMonth]} $selectedYear';
  }
}
