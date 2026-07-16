import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/customers/models/payment.dart';

class PaymentRepository {
  Future<List<Payment>> getByServiceId(int serviceId) async {
    final db = await DatabaseService.database;
    final maps = await db.query(
      'payments',
      where: 'service_id = ?',
      whereArgs: [serviceId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Payment.fromMap(map)).toList();
  }

  Future<double> getTotalForService(int serviceId) async {
    final db = await DatabaseService.database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM payments WHERE service_id = ?',
      [serviceId],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<int> insert(Payment payment) async {
    final db = await DatabaseService.database;
    return await db.insert('payments', payment.toMap());
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('payments', where: 'id = ?', whereArgs: [id]);
  }
}
