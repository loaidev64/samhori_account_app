import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/customers/models/service.dart';

class ServiceRepository {
  Future<List<Service>> getByCustomerId(int customerId) async {
    final db = await DatabaseService.database;
    final maps = await db.query(
      'services',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'id DESC',
    );
    return maps.map((map) => Service.fromMap(map)).toList();
  }

  Future<int> insert(Service service) async {
    final db = await DatabaseService.database;
    return await db.insert('services', service.toMap());
  }

  Future<int> update(Service service) async {
    final db = await DatabaseService.database;
    return await db.update(
      'services',
      service.toMap(),
      where: 'id = ?',
      whereArgs: [service.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('services', where: 'id = ?', whereArgs: [id]);
  }
}
