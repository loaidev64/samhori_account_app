import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/sellers/models/seller.dart';

class SellerRepository {
  Future<List<Seller>> getAll() async {
    final db = await DatabaseService.database;
    final maps = await db.query('sellers', orderBy: 'id DESC');
    return maps.map((map) => Seller.fromMap(map)).toList();
  }

  Future<Seller?> getById(int id) async {
    final db = await DatabaseService.database;
    final maps = await db.query('sellers', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return Seller.fromMap(maps.first);
  }

  Future<int> insert(Seller item) async {
    final db = await DatabaseService.database;
    return await db.insert('sellers', item.toMap());
  }

  Future<int> update(Seller item) async {
    final db = await DatabaseService.database;
    return await db.update(
      'sellers',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('sellers', where: 'id = ?', whereArgs: [id]);
  }
}
