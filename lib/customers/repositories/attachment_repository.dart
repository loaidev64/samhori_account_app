import 'package:samhori_account_app/core/services/database_service.dart';
import 'package:samhori_account_app/customers/models/attachment.dart';

class AttachmentRepository {
  Future<List<Attachment>> getByCustomerId(int customerId) async {
    final db = await DatabaseService.database;
    final maps = await db.query(
      'attachments',
      where: 'customer_id = ?',
      whereArgs: [customerId],
      orderBy: 'created_at DESC',
    );
    return maps.map((map) => Attachment.fromMap(map)).toList();
  }

  Future<int> insert(Attachment attachment) async {
    final db = await DatabaseService.database;
    return await db.insert('attachments', attachment.toMap());
  }

  Future<int> delete(int id) async {
    final db = await DatabaseService.database;
    return await db.delete('attachments', where: 'id = ?', whereArgs: [id]);
  }
}
