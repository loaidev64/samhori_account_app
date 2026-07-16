import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/customers/models/customer.dart';

class CustomerRepository {
  Future<List<Customer>> getAll() async {
    final db = await DatabaseService.database;
    final maps = await db.query('customers', orderBy: 'id DESC');
    return maps.map((map) => Customer.fromMap(map)).toList();
  }

  Future<Customer?> getById(int id) async {
    final db = await DatabaseService.database;
    final maps = await db.query('customers', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Customer.fromMap(maps.first);
  }

  Future<int> insert(Customer customer) async {
    final db = await DatabaseService.database;
    return await db.insert('customers', customer.toMap());
  }

  Future<int> update(Customer customer) async {
    final db = await DatabaseService.database;
    return await db.update(
      'customers',
      customer.toMap(),
      where: 'id = ?',
      whereArgs: [customer.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('customers', where: 'id = ?', whereArgs: [id]);
  }
}
