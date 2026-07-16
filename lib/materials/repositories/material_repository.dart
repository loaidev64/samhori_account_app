import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/materials/models/material.dart';

class MaterialRepository {
  Future<List<MaterialItem>> getAll() async {
    final db = await DatabaseService.database;
    final maps = await db.query('materials', orderBy: 'id DESC');
    return maps.map((map) => MaterialItem.fromMap(map)).toList();
  }

  Future<MaterialItem?> getById(int id) async {
    final db = await DatabaseService.database;
    final maps = await db.query('materials', where: 'id = ?', whereArgs: [id]);
    if (maps.isEmpty) return null;
    return MaterialItem.fromMap(maps.first);
  }

  Future<int> insert(MaterialItem item) async {
    final db = await DatabaseService.database;
    return await db.insert('materials', item.toMap());
  }

  Future<int> update(MaterialItem item) async {
    final db = await DatabaseService.database;
    return await db.update(
      'materials',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('materials', where: 'id = ?', whereArgs: [id]);
  }
}
