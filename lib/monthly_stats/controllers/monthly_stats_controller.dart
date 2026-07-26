import 'package:get/get.dart';
import 'package:samhori_account_app/monthly_stats/models/monthly_stats.dart';
import 'package:samhori_account_app/monthly_stats/repositories/stats_repository.dart';

class MonthlyStatsController extends GetxController {
  final StatsRepository _repository = StatsRepository();

  final stats = Rx<MonthlyStats?>(null);
  final isLoading = false.obs;

  int selectedYear = DateTime.now().year;
  int selectedMonth = DateTime.now().month;

  List<int> get years => [2028, 2027, 2026];

  @override
  void onInit() {
    super.onInit();
    loadStats();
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
