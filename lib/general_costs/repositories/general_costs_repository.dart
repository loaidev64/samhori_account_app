import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/general_costs/models/general_cost.dart';

class GeneralCostsRepository {
  Future<List<GeneralCost>> getAll() async {
    final db = await DatabaseService.database;
    final maps = await db.query('general_costs', orderBy: 'id DESC');
    return maps.map((map) => GeneralCost.fromMap(map)).toList();
  }

  Future<GeneralCost?> getById(int id) async {
    final db = await DatabaseService.database;
    final maps = await db.query('general_costs', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return GeneralCost.fromMap(maps.first);
  }

  Future<int> insert(GeneralCost item) async {
    final db = await DatabaseService.database;
    return await db.insert('general_costs', item.toMap());
  }

  Future<int> update(GeneralCost item) async {
    final db = await DatabaseService.database;
    return await db.update(
      'general_costs',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('general_costs', where: 'id = ?', whereArgs: [id]);
  }

  Future<List<String>> getDistinctNames() async {
    final db = await DatabaseService.database;
    final maps = await db.rawQuery('SELECT DISTINCT name FROM general_costs ORDER BY name');
    return maps.map((m) => m['name'] as String).toList();
  }
}
