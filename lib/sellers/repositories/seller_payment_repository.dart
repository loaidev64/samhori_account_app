import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/sellers/models/seller_payment.dart';

class SellerPaymentRepository {
  Future<List<SellerPayment>> getBySellerId(int sellerId, {int? customerId}) async {
    final db = await DatabaseService.database;
    final where = customerId != null
        ? 'seller_id = ? AND customer_id = ?'
        : 'seller_id = ?';
    final args = customerId != null ? [sellerId, customerId] : [sellerId];
    final maps = await db.rawQuery('''
      SELECT sp.*, c.name as customer_name
      FROM seller_payments sp
      LEFT JOIN customers c ON sp.customer_id = c.id
      WHERE $where
      ORDER BY sp.created_at DESC
    ''', args);
    return maps.map((map) => SellerPayment.fromMap(map)).toList();
  }

  Future<double> getTotalForSeller(int sellerId, {int? customerId}) async {
    final db = await DatabaseService.database;
    final where = customerId != null
        ? 'seller_id = ? AND customer_id = ?'
        : 'seller_id = ?';
    final args = customerId != null ? [sellerId, customerId] : [sellerId];
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(amount), 0) as total FROM seller_payments WHERE $where',
      args,
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<List<Map<String, dynamic>>> getCustomersBySeller(int sellerId) async {
    final db = await DatabaseService.database;
    return await db.rawQuery('''
      SELECT DISTINCT c.id, c.name
      FROM service_costs sc
      INNER JOIN services sv ON sc.service_id = sv.id
      INNER JOIN customers c ON sv.customer_id = c.id
      WHERE sc.seller_id = ?
      ORDER BY c.name
    ''', [sellerId]);
  }

  Future<int> insert(SellerPayment payment) async {
    final db = await DatabaseService.database;
    return await db.insert('seller_payments', payment.toMap());
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('seller_payments', where: 'id = ?', whereArgs: [id]);
  }
}
