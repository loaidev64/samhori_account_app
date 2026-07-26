import 'dart:convert';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:samhori_account_app/core/services/database_service.dart';

class TelegramService {
  static const String _botToken = '8861250740:AAEgmxDzdi7DwsfHHP3fb2U6lfUMg0yqOnY';
  static const String _baseUrl = 'https://api.telegram.org';

  static List<String> get _chatIds => kDebugMode
      ? ['753809182']
      : ['1093898705', '6145969229'];

  Future<bool> sendMessage(String text) async {
    final uri = Uri.parse('$_baseUrl/bot$_botToken/sendMessage');
    bool allOk = true;
    for (final chatId in _chatIds) {
      try {
        final response = await http.post(
          uri,
          headers: {'Content-Type': 'application/json'},
          body: jsonEncode({
            'chat_id': chatId,
            'text': text,
          }),
        );
        if (response.statusCode == 200) {
          final body = jsonDecode(response.body);
          if (body['ok'] != true) {
            allOk = false;
          }
        } else {
          allOk = false;
        }
      } catch (e) {
        allOk = false;
      }
    }
    return allOk;
  }

  Future<void> sendOrStore(String text) async {
    final sent = await sendMessage(text);
    if (!sent) {
      await storePendingMessage(text);
    } else {
      await flushPendingMessages();
    }
  }

  Future<void> storePendingMessage(String text) async {
    final db = await DatabaseService.database;
    await db.insert('pending_telegram_messages', {
      'text': text,
      'created_at': DateTime.now().toIso8601String(),
    });
  }

  Future<void> flushPendingMessages() async {
    final db = await DatabaseService.database;
    final pending = await db.query('pending_telegram_messages', orderBy: 'id ASC');
    for (final row in pending) {
      final sent = await sendMessage(row['text'] as String);
      if (sent) {
        await db.delete('pending_telegram_messages', where: 'id = ?', whereArgs: [row['id']]);
      }
    }
  }
}
