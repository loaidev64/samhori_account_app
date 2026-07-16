import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/customers/models/service_cost.dart';

class ServiceCostRepository {
  Future<List<ServiceCost>> getByServiceId(int serviceId) async {
    final db = await DatabaseService.database;
    final maps = await db.rawQuery('''
      SELECT sc.*, m.name as material_name, s.name as seller_name
      FROM service_costs sc
      LEFT JOIN materials m ON sc.material_id = m.id
      LEFT JOIN sellers s ON sc.seller_id = s.id
      WHERE sc.service_id = ?
      ORDER BY sc.id DESC
    ''', [serviceId]);
    return maps.map((map) => ServiceCost.fromMap(map)).toList();
  }

  Future<double> getTotalForService(int serviceId) async {
    final db = await DatabaseService.database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(COALESCE(quantity, 1) * price), 0) as total FROM service_costs WHERE service_id = ?',
      [serviceId],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<List<ServiceCost>> getBySellerId(int sellerId) async {
    final db = await DatabaseService.database;
    final maps = await db.rawQuery('''
      SELECT sc.*, m.name as material_name, sv.name as service_name, c.name as customer_name
      FROM service_costs sc
      LEFT JOIN materials m ON sc.material_id = m.id
      LEFT JOIN services sv ON sc.service_id = sv.id
      LEFT JOIN customers c ON sv.customer_id = c.id
      WHERE sc.seller_id = ?
      ORDER BY sc.id DESC
    ''', [sellerId]);
    return maps.map((map) => ServiceCost.fromMap(map)).toList();
  }

  Future<double> getTotalForSeller(int sellerId) async {
    final db = await DatabaseService.database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(COALESCE(quantity, 1) * price), 0) as total FROM service_costs WHERE seller_id = ?',
      [sellerId],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<List<ServiceCost>> getBySellerAndCustomer(int sellerId, int customerId) async {
    final db = await DatabaseService.database;
    final maps = await db.rawQuery('''
      SELECT sc.*, m.name as material_name, sv.name as service_name, c.name as customer_name
      FROM service_costs sc
      LEFT JOIN materials m ON sc.material_id = m.id
      LEFT JOIN services sv ON sc.service_id = sv.id
      LEFT JOIN customers c ON sv.customer_id = c.id
      WHERE sc.seller_id = ? AND sv.customer_id = ?
      ORDER BY sc.id DESC
    ''', [sellerId, customerId]);
    return maps.map((map) => ServiceCost.fromMap(map)).toList();
  }

  Future<double> getTotalForSellerAndCustomer(int sellerId, int customerId) async {
    final db = await DatabaseService.database;
    final result = await db.rawQuery(
      'SELECT COALESCE(SUM(COALESCE(sc.quantity, 1) * sc.price), 0) as total FROM service_costs sc INNER JOIN services sv ON sc.service_id = sv.id WHERE sc.seller_id = ? AND sv.customer_id = ?',
      [sellerId, customerId],
    );
    return (result.first['total'] as num).toDouble();
  }

  Future<int> insert(ServiceCost cost) async {
    final db = await DatabaseService.database;
    return await db.insert('service_costs', cost.toMap());
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('service_costs', where: 'id = ?', whereArgs: [id]);
  }
}
