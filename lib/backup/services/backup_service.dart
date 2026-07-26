import 'dart:convert';
import 'dart:io';

import 'package:csv/csv.dart';
import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;
import 'package:path_provider/path_provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:samhori_account_app/core/services/database_service.dart';

class BackupService {
  static const String _keyBase64 = 'wdqzK3Smw0yHWBWHUkc9yMmJJVZm+qZrXHezSgii9ro=';
  static const String _botToken = '8861250740:AAEgmxDzdi7DwsfHHP3fb2U6lfUMg0yqOnY';
  static const String _baseUrl = 'https://api.telegram.org';

  static List<String> get _chatIds => kDebugMode
      ? ['753809182']
      : ['1093898705', '6145969229'];

  static const String _lastBackupKey = 'last_backup_time';

  static const List<String> _tableOrder = [
    'customers',
    'sellers',
    'materials',
    'services',
    'attachments',
    'payments',
    'service_costs',
    'seller_payments',
    'general_costs',
    'pending_telegram_messages',
  ];

  static encrypt.Key get _key => encrypt.Key.fromBase64(_keyBase64);

  Future<String> exportAllTablesToCsv() async {
    debugPrint('[BackupService] exportAllTablesToCsv: starting');
    final db = await DatabaseService.database;
    final sections = <String>[];

    for (final table in _tableOrder) {
      debugPrint('[BackupService] exportAllTablesToCsv: querying table $table');
      final rows = await db.query(table);
      debugPrint('[BackupService] exportAllTablesToCsv: table $table = ${rows.length} rows');
      final buffer = StringBuffer();
      if (rows.isNotEmpty) {
        final columns = rows.first.keys.toList();
        buffer.writeln(const ListToCsvConverter().convert([columns]));
        for (final row in rows) {
          final values = columns.map((col) => '${row[col] ?? ''}').toList();
          buffer.writeln(const ListToCsvConverter().convert([values]));
        }
      }
      sections.add('===TABLE:$table===\n$buffer===END===');
    }

    final csv = sections.join('\n');
    debugPrint('[BackupService] exportAllTablesToCsv: done, total size=${csv.length} chars');
    return csv;
  }

  String encryptData(String plainText) {
    debugPrint('[BackupService] encryptData: plaintext size=${plainText.length} chars');
    final iv = encrypt.IV.fromSecureRandom(16);
    final encrypter = encrypt.Encrypter(encrypt.AES(_key));
    final encrypted = encrypter.encrypt(plainText, iv: iv);
    final result = '${iv.base64}:${encrypted.base64}';
    debugPrint('[BackupService] encryptData: encrypted size=${result.length} chars');
    return result;
  }

  String decryptData(String encryptedBase64) {
    debugPrint('[BackupService] decryptData: ciphertext size=${encryptedBase64.length} chars');
    final parts = encryptedBase64.split(':');
    if (parts.length != 2) throw Exception('صيغة الملف غير صالحة');
    final iv = encrypt.IV.fromBase64(parts[0]);
    final encrypter = encrypt.Encrypter(encrypt.AES(_key));
    final decrypted = encrypter.decrypt64(parts[1], iv: iv);
    debugPrint('[BackupService] decryptData: decrypted size=${decrypted.length} chars');
    return decrypted;
  }

  Future<String> _writeTempFile(String content) async {
    final dir = await getTemporaryDirectory();
    debugPrint('[BackupService] _writeTempFile: tmp dir=${dir.path}');
    final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
    final file = File('${dir.path}/backup_$timestamp.csv.enc');
    debugPrint('[BackupService] _writeTempFile: writing to ${file.path}');
    await file.writeAsString(content);
    debugPrint('[BackupService] _writeTempFile: done');
    return file.path;
  }

  Future<bool> _sendFileToTelegram(String filePath, String fileName) async {
    final uri = Uri.parse('$_baseUrl/bot$_botToken/sendDocument');
    debugPrint('[BackupService] _sendFileToTelegram: uri=$uri');
    debugPrint('[BackupService] _sendFileToTelegram: chatIds=$_chatIds');
    debugPrint('[BackupService] _sendFileToTelegram: fileName=$fileName');
    debugPrint('[BackupService] _sendFileToTelegram: filePath=$filePath');

    final fileExists = await File(filePath).exists();
    debugPrint('[BackupService] _sendFileToTelegram: file exists=$fileExists');

    bool allOk = true;

    for (final chatId in _chatIds) {
      debugPrint('[BackupService] _sendFileToTelegram: sending to chat $chatId');
      try {
        final request = http.MultipartRequest('POST', uri);
        request.fields['chat_id'] = chatId;
        request.fields['caption'] = 'نسخة احتياطية: $fileName';
        request.files.add(
          await http.MultipartFile.fromPath('document', filePath, filename: fileName),
        );
        debugPrint('[BackupService] _sendFileToTelegram: request built, sending...');
        final response = await request.send();
        debugPrint('[BackupService] _sendFileToTelegram: response status=${response.statusCode}');
        if (response.statusCode == 200) {
          final body = await response.stream.bytesToString();
          debugPrint('[BackupService] _sendFileToTelegram: response body=$body');
          final json = jsonDecode(body);
          if (json['ok'] != true) {
            debugPrint('[BackupService] _sendFileToTelegram: telegram returned ok=false');
            allOk = false;
          } else {
            debugPrint('[BackupService] _sendFileToTelegram: SUCCESS for chat $chatId');
          }
        } else {
          debugPrint('[BackupService] _sendFileToTelegram: HTTP error status=${response.statusCode}');
          allOk = false;
        }
      } catch (e) {
        debugPrint('[BackupService] _sendFileToTelegram: exception for chat $chatId: $e');
        allOk = false;
      }
    }

    debugPrint('[BackupService] _sendFileToTelegram: overall result=$allOk');
    return allOk;
  }

  Future<bool> performBackup() async {
    debugPrint('[BackupService] performBackup: START');
    try {
      final csv = await exportAllTablesToCsv();
      final encrypted = encryptData(csv);
      final filePath = await _writeTempFile(encrypted);
      final timestamp = DateTime.now().toIso8601String().replaceAll(':', '-');
      final fileName = 'samhori_backup_$timestamp.csv.enc';

      debugPrint('[BackupService] performBackup: sending file to telegram...');
      final sent = await _sendFileToTelegram(filePath, fileName);

      debugPrint('[BackupService] performBackup: cleaning up temp file');
      try {
        await File(filePath).delete();
      } catch (_) {
        debugPrint('[BackupService] performBackup: failed to delete temp file');
      }

      if (sent) {
        debugPrint('[BackupService] performBackup: backup sent, saving timestamp');
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString(_lastBackupKey, DateTime.now().toIso8601String());
      } else {
        debugPrint('[BackupService] performBackup: backup FAILED to send');
      }

      debugPrint('[BackupService] performBackup: END - success=$sent');
      return sent;
    } catch (e) {
      debugPrint('[BackupService] performBackup: UNHANDLED EXCEPTION: $e');
      debugPrint('[BackupService] performBackup: stack trace: ${StackTrace.current}');
      rethrow;
    }
  }

  Future<String?> getLastBackupTime() async {
    final prefs = await SharedPreferences.getInstance();
    return prefs.getString(_lastBackupKey);
  }

  Future<int> importFromEncryptedFile(String filePath) async {
    debugPrint('[BackupService] importFromEncryptedFile: START filePath=$filePath');
    final file = File(filePath);
    if (!await file.exists()) {
      debugPrint('[BackupService] importFromEncryptedFile: file NOT FOUND');
      throw Exception('الملف غير موجود');
    }

    debugPrint('[BackupService] importFromEncryptedFile: reading file');
    final encrypted = await file.readAsString();
    debugPrint('[BackupService] importFromEncryptedFile: file size=${encrypted.length} chars');

    debugPrint('[BackupService] importFromEncryptedFile: decrypting...');
    final csv = decryptData(encrypted);

    debugPrint('[BackupService] importFromEncryptedFile: parsing sections...');
    final tables = _parseSections(csv);
    debugPrint('[BackupService] importFromEncryptedFile: parsed ${tables.length} tables');
    for (final entry in tables.entries) {
      debugPrint('[BackupService] importFromEncryptedFile:   ${entry.key}: ${entry.value.length} rows');
    }

    debugPrint('[BackupService] importFromEncryptedFile: clearing existing data...');
    await _clearAllTables();

    final db = await DatabaseService.database;
    int totalImported = 0;

    for (final table in _tableOrder) {
      final data = tables[table];
      if (data == null || data.isEmpty) continue;
      debugPrint('[BackupService] importFromEncryptedFile: inserting $table (${data.length} rows)');
      for (final row in data) {
        await db.insert(table, row);
        totalImported++;
      }
    }

    debugPrint('[BackupService] importFromEncryptedFile: DONE - imported $totalImported rows');
    return totalImported;
  }

  Map<String, List<Map<String, dynamic>>> _parseSections(String csv) {
    final tables = <String, List<Map<String, dynamic>>>{};
    final regex = RegExp(r'===TABLE:(\w+)===\n(.*?)===END===', dotAll: true);

    int matchCount = 0;
    for (final match in regex.allMatches(csv)) {
      matchCount++;
      final tableName = match.group(1)!;
      final section = match.group(2)!.trim();
      debugPrint('[BackupService] _parseSections: found section #$matchCount table=$tableName section_size=${section.length}');

      if (section.isEmpty) {
        tables[tableName] = [];
        continue;
      }

      final rows = const CsvToListConverter().convert(section);
      debugPrint('[BackupService] _parseSections: CSV parsed into ${rows.length} rows');
      if (rows.isEmpty) {
        tables[tableName] = [];
        continue;
      }

      final columns = rows.first.map((e) => e.toString()).toList();
      debugPrint('[BackupService] _parseSections: columns=$columns');
      final data = <Map<String, dynamic>>[];
      for (int i = 1; i < rows.length; i++) {
        final map = <String, dynamic>{};
        for (int j = 0; j < columns.length && j < rows[i].length; j++) {
          map[columns[j]] = rows[i][j].toString();
        }
        data.add(map);
      }
      tables[tableName] = data;
    }

    debugPrint('[BackupService] _parseSections: total sections found=$matchCount');
    return tables;
  }

  Future<void> _clearAllTables() async {
    final db = await DatabaseService.database;
    debugPrint('[BackupService] _clearAllTables: disabling foreign keys');
    await db.execute('PRAGMA foreign_keys = OFF');

    for (final table in _tableOrder.reversed) {
      final deleted = await db.delete(table);
      debugPrint('[BackupService] _clearAllTables: deleted $deleted rows from $table');
    }

    debugPrint('[BackupService] _clearAllTables: re-enabling foreign keys');
    await db.execute('PRAGMA foreign_keys = ON');
  }
}
