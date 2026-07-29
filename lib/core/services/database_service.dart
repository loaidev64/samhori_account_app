import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';

class DatabaseService {
  static Database? _database;

  static Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  static Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'samhori_accounts.db');
      return await openDatabase(
      path,
      version: 18,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
  }

  static Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE customers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT,
        notes TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE attachments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        file_path TEXT NOT NULL,
        file_type TEXT NOT NULL,
        caption TEXT,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE services (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        customer_id INTEGER NOT NULL,
        name TEXT NOT NULL,
        description TEXT,
        price REAL,
        first_payment REAL NOT NULL,
        percentage REAL NOT NULL DEFAULT 40,
        created_at TEXT NOT NULL,
        FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE materials (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        description TEXT,
        price REAL NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        service_id INTEGER NOT NULL,
        amount REAL NOT NULL,
        is_first_payment INTEGER NOT NULL DEFAULT 0,
        created_at TEXT NOT NULL,
        FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE service_costs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        service_id INTEGER NOT NULL,
        material_id INTEGER,
        quantity INTEGER,
        price REAL,
        seller_id INTEGER,
        created_at TEXT NOT NULL,
        FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
        FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE SET NULL,
        FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE SET NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE sellers (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        address TEXT,
        notes TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE seller_payments (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        seller_id INTEGER NOT NULL,
        customer_id INTEGER,
        amount REAL NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE general_costs (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        notes TEXT,
        cost REAL NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE pending_telegram_messages (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        text TEXT NOT NULL,
        created_at TEXT NOT NULL
      )
    ''');
  }

  static Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('''
        CREATE TABLE attachments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_id INTEGER NOT NULL,
          file_path TEXT NOT NULL,
          file_type TEXT NOT NULL,
          caption TEXT,
          created_at TEXT NOT NULL,
          FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 3) {
      await db.execute('''
        CREATE TABLE services (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          customer_id INTEGER NOT NULL,
          name TEXT NOT NULL,
          description TEXT,
          price REAL NOT NULL,
          first_payment REAL NOT NULL,
          FOREIGN KEY (customer_id) REFERENCES customers(id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 4) {
      await db.execute('''
        CREATE TABLE materials (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          description TEXT,
          price REAL NOT NULL
        )
      ''');
    }
    if (oldVersion < 5) {
      await db.execute('''
        CREATE TABLE payments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          service_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          created_at TEXT NOT NULL,
          FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 6) {
      await db.execute('''
        CREATE TABLE service_costs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          service_id INTEGER NOT NULL,
          material TEXT NOT NULL,
          quantity INTEGER,
          price REAL,
          FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 7) {
      await db.execute('DROP TABLE IF EXISTS service_costs');
      await db.execute('''
        CREATE TABLE service_costs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          service_id INTEGER NOT NULL,
          material_id INTEGER,
          quantity INTEGER,
          price REAL,
          seller TEXT,
          FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
        FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE SET NULL
      )
    ''');
    }
    if (oldVersion < 8) {
      await db.execute('''
        CREATE TABLE sellers (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          address TEXT,
          notes TEXT
        )
      ''');
    }
    if (oldVersion < 9) {
      await db.execute('''
        CREATE TABLE seller_payments (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          seller_id INTEGER NOT NULL,
          amount REAL NOT NULL,
          created_at TEXT NOT NULL,
          FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE CASCADE
        )
      ''');
    }
    if (oldVersion < 10) {
      await db.execute('ALTER TABLE services ADD COLUMN percentage REAL NOT NULL DEFAULT 40');
    }
    if (oldVersion < 11) {
      await db.execute('''
        CREATE TABLE service_costs_new (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          service_id INTEGER NOT NULL,
          material_id INTEGER,
          quantity INTEGER,
          price REAL,
          seller_id INTEGER,
          FOREIGN KEY (service_id) REFERENCES services(id) ON DELETE CASCADE,
          FOREIGN KEY (material_id) REFERENCES materials(id) ON DELETE SET NULL,
          FOREIGN KEY (seller_id) REFERENCES sellers(id) ON DELETE SET NULL
        )
      ''');
      await db.execute('''
        INSERT INTO service_costs_new (id, service_id, material_id, quantity, price, seller_id)
        SELECT sc.id, sc.service_id, sc.material_id, sc.quantity, sc.price, s.id
        FROM service_costs sc
        LEFT JOIN sellers s ON sc.seller = s.name
      ''');
      await db.execute('DROP TABLE IF EXISTS service_costs');
      await db.execute('ALTER TABLE service_costs_new RENAME TO service_costs');
    }
    if (oldVersion < 12) {
      await db.execute('ALTER TABLE seller_payments ADD COLUMN customer_id INTEGER');
    }
    if (oldVersion < 13) {
      await db.execute('''
        CREATE TABLE general_costs (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          name TEXT NOT NULL,
          notes TEXT,
          cost REAL NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 14) {
      await db.execute(
        "ALTER TABLE services ADD COLUMN created_at TEXT NOT NULL DEFAULT '2025-01-01T00:00:00.000'",
      );
      await db.execute(
        "ALTER TABLE service_costs ADD COLUMN created_at TEXT NOT NULL DEFAULT '2025-01-01T00:00:00.000'",
      );
    }
    if (oldVersion < 15) {
      await db.execute('''
        CREATE TABLE pending_telegram_messages (
          id INTEGER PRIMARY KEY AUTOINCREMENT,
          text TEXT NOT NULL,
          created_at TEXT NOT NULL
        )
      ''');
    }
    if (oldVersion < 16) {
      final servicesColumns = await db.rawQuery('PRAGMA table_info(services)');
      final hasServicesCreatedAt =
          servicesColumns.any((c) => c['name'] == 'created_at');
      if (!hasServicesCreatedAt) {
        await db.execute(
          "ALTER TABLE services ADD COLUMN created_at TEXT NOT NULL DEFAULT '2025-01-01T00:00:00.000'",
        );
      }

      final scColumns = await db.rawQuery('PRAGMA table_info(service_costs)');
      final hasScCreatedAt =
          scColumns.any((c) => c['name'] == 'created_at');
      if (!hasScCreatedAt) {
        await db.execute(
          "ALTER TABLE service_costs ADD COLUMN created_at TEXT NOT NULL DEFAULT '2025-01-01T00:00:00.000'",
        );
      }
    }
    if (oldVersion < 17) {
      await db.execute(
        'ALTER TABLE payments ADD COLUMN is_first_payment INTEGER NOT NULL DEFAULT 0',
      );
    }
    if (oldVersion < 18) {
      final paymentColumns = await db.rawQuery('PRAGMA table_info(payments)');
      final hasIsFirstPayment =
          paymentColumns.any((c) => c['name'] == 'is_first_payment');
      if (!hasIsFirstPayment) {
        await db.execute(
          'ALTER TABLE payments ADD COLUMN is_first_payment INTEGER NOT NULL DEFAULT 0',
        );
      }
    }
  }
}
