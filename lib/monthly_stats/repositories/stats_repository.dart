import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/monthly_stats/models/monthly_stats.dart';

class StatsRepository {
  Future<MonthlyStats> getMonthlyStats(int year, int month) async {
    final db = await DatabaseService.database;

    final startDate =
        '$year-${month.toString().padLeft(2, '0')}-01T00:00:00.000';
    final endMonth = month == 12 ? 1 : month + 1;
    final endYear = month == 12 ? year + 1 : year;
    final endDate =
        '$endYear-${endMonth.toString().padLeft(2, '0')}-01T00:00:00.000';

    final now = DateTime.now();
    final endMonthForCumulative =
        endYear > now.year || (endYear == now.year && endMonth > now.month)
            ? DateTime(now.year, now.month + 1, 1).toIso8601String()
            : endDate;

    final generalCostsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(cost), 0) as total FROM general_costs WHERE created_at >= ? AND created_at < ?',
      [startDate, endDate],
    );
    final paymentsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM payments WHERE created_at >= ? AND created_at < ?',
      [startDate, endDate],
    );
    final firstPaymentsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(first_payment), 0) as total FROM services WHERE created_at >= ? AND created_at < ?',
      [startDate, endDate],
    );
    final costsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(COALESCE(quantity, 1) * COALESCE(price, 0)), 0) as total FROM service_costs WHERE created_at >= ? AND created_at < ?',
      [startDate, endDate],
    );
    final sellerPaymentsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM seller_payments WHERE created_at >= ? AND created_at < ?',
      [startDate, endDate],
    );

    final totalServicesPrices =
        await _getServicesPrices(db, '1970-01-01T00:00:00.000', endMonthForCumulative);
    final totalPaymentsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM payments WHERE created_at < ?',
      [endMonthForCumulative],
    );
    final totalFirstPaymentsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(first_payment), 0) as total FROM services WHERE created_at < ?',
      [endMonthForCumulative],
    );
    final totalCostsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(COALESCE(quantity, 1) * COALESCE(price, 0)), 0) as total FROM service_costs WHERE created_at < ?',
      [endMonthForCumulative],
    );
    final totalSellerPaymentsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM seller_payments WHERE created_at < ?',
      [endMonthForCumulative],
    );
    final totalGeneralCostsResult = await db.rawQuery(
      'SELECT COALESCE(SUM(cost), 0) as total FROM general_costs WHERE created_at < ?',
      [endMonthForCumulative],
    );

    final monthlyPayments = (paymentsResult.first['total'] as num).toDouble() +
        (firstPaymentsResult.first['total'] as num).toDouble();
    final cumulativePayments = (totalPaymentsResult.first['total'] as num).toDouble() +
        (totalFirstPaymentsResult.first['total'] as num).toDouble();

    return MonthlyStats(
      year: year,
      month: month,
      generalCosts: (generalCostsResult.first['total'] as num).toDouble(),
      servicesPrices: totalServicesPrices,
      paymentsReceived: monthlyPayments,
      serviceCosts: (costsResult.first['total'] as num).toDouble(),
      sellerPayments: (sellerPaymentsResult.first['total'] as num).toDouble(),
      totalServicesPrices: totalServicesPrices,
      totalPaymentsReceived: cumulativePayments,
      totalServiceCosts: (totalCostsResult.first['total'] as num).toDouble(),
      totalSellerPayments:
          (totalSellerPaymentsResult.first['total'] as num).toDouble(),
      totalGeneralCosts:
          (totalGeneralCostsResult.first['total'] as num).toDouble(),
    );
  }

  Future<double> _getServicesPrices(
      dynamic db, String startDate, String endDate) async {
    final rows = await db.rawQuery('''
      SELECT s.id, s.price, s.percentage, COALESCE(SUM(sc.quantity * sc.price), 0) as total_costs
      FROM services s
      LEFT JOIN service_costs sc ON sc.service_id = s.id
      WHERE s.created_at >= ? AND s.created_at < ?
      GROUP BY s.id
    ''', [startDate, endDate]);

    double total = 0;
    for (final row in rows) {
      final price = (row['price'] as num?)?.toDouble() ?? 0;
      final costs = (row['total_costs'] as num?)?.toDouble() ?? 0;
      final percentage = (row['percentage'] as num?)?.toDouble() ?? 40;

      if (price > 0) {
        total += price;
      } else {
        total += costs * (1 + percentage / 100);
      }
    }
    return total;
  }

  Future<List<Map<String, dynamic>>> getAvailableMonths() async {
    final db = await DatabaseService.database;

    final results = await db.rawQuery('''
      SELECT DISTINCT year, month FROM (
        SELECT CAST(substr(created_at, 1, 4) AS INTEGER) as year,
               CAST(substr(created_at, 6, 2) AS INTEGER) as month
        FROM payments WHERE created_at IS NOT NULL
        UNION
        SELECT CAST(substr(created_at, 1, 4) AS INTEGER) as year,
               CAST(substr(created_at, 6, 2) AS INTEGER) as month
        FROM general_costs WHERE created_at IS NOT NULL
        UNION
        SELECT CAST(substr(created_at, 1, 4) AS INTEGER) as year,
               CAST(substr(created_at, 6, 2) AS INTEGER) as month
        FROM seller_payments WHERE created_at IS NOT NULL
        UNION
        SELECT CAST(substr(created_at, 1, 4) AS INTEGER) as year,
               CAST(substr(created_at, 6, 2) AS INTEGER) as month
        FROM services WHERE created_at IS NOT NULL
        UNION
        SELECT CAST(substr(created_at, 1, 4) AS INTEGER) as year,
               CAST(substr(created_at, 6, 2) AS INTEGER) as month
        FROM service_costs WHERE created_at IS NOT NULL
      )
      ORDER BY year DESC, month DESC
    ''');

    return results;
  }
}
