// خدمة قاعدة البيانات المحلية
import 'dart:async';
import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/index.dart';
import '../utils/constants.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _database;
  final _dbLock = Completer<void>();

  Future<Database> get database async {
    if (_database != null) return _database!;
    await _dbLock.future;
    return _database!;
  }

  Future<void> initialize() async {
    if (_database != null) return;
    
    final databasesPath = await getDatabasesPath();
    final path = join(databasesPath, AppConstants.databaseName);
    
    _database = await openDatabase(
      path,
      version: AppConstants.databaseVersion,
      onCreate: _onCreate,
      onUpgrade: _onUpgrade,
    );
    
    _dbLock.complete();
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE ${AppConstants.tableTransactions} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        type TEXT NOT NULL,
        amount REAL NOT NULL,
        currency TEXT NOT NULL,
        description TEXT,
        dateTime INTEGER NOT NULL,
        category TEXT,
        employeeId TEXT,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableEmployees} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        name TEXT NOT NULL,
        position TEXT,
        baseSalary REAL NOT NULL,
        currency TEXT NOT NULL,
        phone TEXT,
        email TEXT,
        address TEXT,
        hireDate INTEGER NOT NULL,
        isActive INTEGER NOT NULL DEFAULT 1,
        notes TEXT,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableSalarySheets} (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        title TEXT NOT NULL,
        periodStart INTEGER NOT NULL,
        periodEnd INTEGER NOT NULL,
        currency TEXT NOT NULL,
        notes TEXT,
        isFinalized INTEGER NOT NULL DEFAULT 0,
        createdAt INTEGER NOT NULL,
        updatedAt INTEGER NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableSalarySheets}_items (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        salarySheetId INTEGER NOT NULL,
        employeeId INTEGER NOT NULL,
        employeeName TEXT NOT NULL,
        employeePosition TEXT,
        baseSalary REAL NOT NULL,
        allowances REAL NOT NULL DEFAULT 0,
        deductions REAL NOT NULL DEFAULT 0,
        netSalary REAL NOT NULL,
        currency TEXT NOT NULL,
        notes TEXT,
        isPaid INTEGER NOT NULL DEFAULT 0,
        paidDate INTEGER,
        FOREIGN KEY (salarySheetId) REFERENCES ${AppConstants.tableSalarySheets} (id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE ${AppConstants.tableSettings} (
        key TEXT PRIMARY KEY,
        value TEXT NOT NULL
      )
    ''');

    // إنشاء فهارس لتحسين الأداء
    await db.execute('''
      CREATE INDEX idx_transactions_dateTime ON ${AppConstants.tableTransactions}(dateTime)
    ''');
    await db.execute('''
      CREATE INDEX idx_transactions_type ON ${AppConstants.tableTransactions}(type)
    ''');
    await db.execute('''
      CREATE INDEX idx_transactions_currency ON ${AppConstants.tableTransactions}(currency)
    ''');
    await db.execute('''
      CREATE INDEX idx_employees_isActive ON ${AppConstants.tableEmployees}(isActive)
    ''');
    await db.execute('''
      CREATE INDEX idx_salary_sheets_period ON ${AppConstants.tableSalarySheets}(periodStart, periodEnd)
    ''');
  }

  Future<void> _onUpgrade(Database db, int oldVersion, int newVersion) async {
    // التعامل مع ترقيات قاعدة البيانات المستقبلية
    if (oldVersion < 2) {
      // إضافة أعمدة جديدة إذا لزم الأمر
    }
  }

  // ==================== عمليات المعاملات ====================

  Future<int> insertTransaction(Transaction transaction) async {
    final db = await database;
    return await db.insert(
      AppConstants.tableTransactions,
      transaction.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateTransaction(Transaction transaction) async {
    final db = await database;
    return await db.update(
      AppConstants.tableTransactions,
      transaction.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [transaction.id],
    );
  }

  Future<int> deleteTransaction(int id) async {
    final db = await database;
    return await db.delete(
      AppConstants.tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Transaction?> getTransaction(int id) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableTransactions,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Transaction.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Transaction>> getAllTransactions({
    String? type,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
    int? limit,
    int? offset,
    String orderBy = 'dateTime DESC',
  }) async {
    final db = await database;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    List<String> conditions = [];
    
    if (type != null) {
      conditions.add('type = ?');
      whereArgs.add(type);
    }
    if (currency != null) {
      conditions.add('currency = ?');
      whereArgs.add(currency);
    }
    if (startDate != null) {
      conditions.add('dateTime >= ?');
      whereArgs.add(startDate.millisecondsSinceEpoch);
    }
    if (endDate != null) {
      conditions.add('dateTime <= ?');
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }
    
    if (conditions.isNotEmpty) {
      whereClause = conditions.join(' AND ');
    }
    
    final maps = await db.query(
      AppConstants.tableTransactions,
      where: whereClause.isEmpty ? null : whereClause,
      whereArgs: whereArgs.isEmpty ? null : whereArgs,
      orderBy: orderBy,
      limit: limit,
      offset: offset,
    );
    
    return maps.map((map) => Transaction.fromMap(map)).toList();
  }

  Future<int> getTransactionCount({
    String? type,
    String? currency,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    
    String whereClause = '';
    List<dynamic> whereArgs = [];
    
    List<String> conditions = [];
    
    if (type != null) {
      conditions.add('type = ?');
      whereArgs.add(type);
    }
    if (currency != null) {
      conditions.add('currency = ?');
      whereArgs.add(currency);
    }
    if (startDate != null) {
      conditions.add('dateTime >= ?');
      whereArgs.add(startDate.millisecondsSinceEpoch);
    }
    if (endDate != null) {
      conditions.add('dateTime <= ?');
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }
    
    if (conditions.isNotEmpty) {
      whereClause = conditions.join(' AND ');
    }
    
    final result = await db.rawQuery(
      'SELECT COUNT(*) as count FROM ${AppConstants.tableTransactions}'
      '${whereClause.isEmpty ? '' : ' WHERE $whereClause'}',
      whereArgs.isEmpty ? null : whereArgs,
    );
    
    return Sqflite.firstIntValue(result) ?? 0;
  }

  Future<double> getTotalAmount({
    required String type,
    required String currency,
    DateTime? startDate,
    DateTime? endDate,
  }) async {
    final db = await database;
    
    List<String> conditions = ['type = ?', 'currency = ?'];
    List<dynamic> whereArgs = [type, currency];
    
    if (startDate != null) {
      conditions.add('dateTime >= ?');
      whereArgs.add(startDate.millisecondsSinceEpoch);
    }
    if (endDate != null) {
      conditions.add('dateTime <= ?');
      whereArgs.add(endDate.millisecondsSinceEpoch);
    }
    
    final whereClause = conditions.join(' AND ');
    
    final result = await db.rawQuery(
      'SELECT SUM(amount) as total FROM ${AppConstants.tableTransactions} WHERE $whereClause',
      whereArgs,
    );
    
    return (result.first['total'] as num?)?.toDouble() ?? 0.0;
  }

  // ==================== عمليات الموظفين ====================

  Future<int> insertEmployee(Employee employee) async {
    final db = await database;
    return await db.insert(
      AppConstants.tableEmployees,
      employee.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateEmployee(Employee employee) async {
    final db = await database;
    return await db.update(
      AppConstants.tableEmployees,
      employee.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [employee.id],
    );
  }

  Future<int> deleteEmployee(int id) async {
    final db = await database;
    return await db.delete(
      AppConstants.tableEmployees,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<Employee?> getEmployee(int id) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableEmployees,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return Employee.fromMap(maps.first);
    }
    return null;
  }

  Future<List<Employee>> getAllEmployees({bool activeOnly = true}) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableEmployees,
      where: activeOnly ? 'isActive = 1' : null,
      orderBy: 'name ASC',
    );
    return maps.map((map) => Employee.fromMap(map)).toList();
  }

  // ==================== عمليات أوراق الرواتب ====================

  Future<int> insertSalarySheet(SalarySheet salarySheet) async {
    final db = await database;
    final id = await db.insert(
      AppConstants.tableSalarySheets,
      salarySheet.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
    
    // إدراج العناصر
    for (final item in salarySheet.items) {
      await db.insert(
        '${AppConstants.tableSalarySheets}_items',
        item.copyWith(salarySheetId: id).toMap(),
      );
    }
    
    return id;
  }

  Future<int> updateSalarySheet(SalarySheet salarySheet) async {
    final db = await database;
    
    // تحديث الورقة الرئيسية
    await db.update(
      AppConstants.tableSalarySheets,
      salarySheet.copyWith(updatedAt: DateTime.now()).toMap(),
      where: 'id = ?',
      whereArgs: [salarySheet.id],
    );
    
    // حذف العناصر القديمة وإدراج الجديدة
    await db.delete(
      '${AppConstants.tableSalarySheets}_items',
      where: 'salarySheetId = ?',
      whereArgs: [salarySheet.id],
    );
    
    for (final item in salarySheet.items) {
      await db.insert(
        '${AppConstants.tableSalarySheets}_items',
        item.copyWith(salarySheetId: salarySheet.id).toMap(),
      );
    }
    
    return salarySheet.id!;
  }

  Future<int> deleteSalarySheet(int id) async {
    final db = await database;
    // العناصر ستُحذف تلقائياً بسبب CASCADE
    return await db.delete(
      AppConstants.tableSalarySheets,
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<SalarySheet?> getSalarySheet(int id) async {
    final db = await database;
    
    final sheetMaps = await db.query(
      AppConstants.tableSalarySheets,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );
    
    if (sheetMaps.isEmpty) return null;
    
    final sheet = SalarySheet.fromMap(sheetMaps.first);
    
    final itemMaps = await db.query(
      '${AppConstants.tableSalarySheets}_items',
      where: 'salarySheetId = ?',
      whereArgs: [id],
    );
    
    final items = itemMaps.map((map) => SalarySheetItem.fromMap(map)).toList();
    
    return sheet.copyWith(items: items);
  }

  Future<List<SalarySheet>> getAllSalarySheets() async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableSalarySheets,
      orderBy: 'periodStart DESC',
    );
    
    List<SalarySheet> sheets = [];
    for (final map in maps) {
      final sheet = SalarySheet.fromMap(map);
      final itemMaps = await db.query(
        '${AppConstants.tableSalarySheets}_items',
        where: 'salarySheetId = ?',
        whereArgs: [sheet.id],
      );
      final items = itemMaps.map((m) => SalarySheetItem.fromMap(m)).toList();
      sheets.add(sheet.copyWith(items: items));
    }
    
    return sheets;
  }

  // ==================== عمليات الإعدادات ====================

  Future<void> saveSetting(String key, String value) async {
    final db = await database;
    await db.insert(
      AppConstants.tableSettings,
      {'key': key, 'value': value},
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<String?> getSetting(String key) async {
    final db = await database;
    final maps = await db.query(
      AppConstants.tableSettings,
      where: 'key = ?',
      whereArgs: [key],
      limit: 1,
    );
    if (maps.isNotEmpty) {
      return maps.first['value'] as String?;
    }
    return null;
  }

  Future<void> deleteSetting(String key) async {
    final db = await database;
    await db.delete(
      AppConstants.tableSettings,
      where: 'key = ?',
      whereArgs: [key],
    );
  }

  Future<Map<String, String>> getAllSettings() async {
    final db = await database;
    final maps = await db.query(AppConstants.tableSettings);
    return {for (var map in maps) map['key'] as String: map['value'] as String};
  }

  // ==================== عمليات النسخ الاحتياطي ====================

  Future<BackupData> exportAllData() async {
    final transactions = await getAllTransactions();
    final employees = await getAllEmployees(activeOnly: false);
    final salarySheets = await getAllSalarySheets();
    final settingsMap = await getAllSettings();
    
    // بناء إعدادات التطبيق
    final settings = AppSettings(
      themeMode: ThemeMode.values[int.tryParse(settingsMap['themeMode'] ?? '0') ?? 0],
      locale: Locale(
        settingsMap['localeLanguage'] ?? 'ar',
        settingsMap['localeCountry'] ?? 'AE',
      ),
      defaultCurrency: settingsMap['defaultCurrency'] ?? AppConstants.currencyUSD,
      backupEnabled: settingsMap['backupEnabled'] == '1',
      autoBackup: settingsMap['autoBackup'] == '1',
      googleDriveToken: settingsMap['googleDriveToken'],
      lastBackupDate: settingsMap['lastBackupDate'] != null
          ? DateTime.fromMillisecondsSinceEpoch(int.parse(settingsMap['lastBackupDate']!))
          : null,
      notificationsEnabled: settingsMap['notificationsEnabled'] != '0',
      soundEnabled: settingsMap['soundEnabled'] != '0',
      vibrationEnabled: settingsMap['vibrationEnabled'] != '0',
      autoBackupInterval: int.tryParse(settingsMap['autoBackupInterval'] ?? '24') ?? 24,
      backupFolderPath: settingsMap['backupFolderPath'],
      showDecimalsForIQD: settingsMap['showDecimalsForIQD'] == '1',
      dateFormat: settingsMap['dateFormat'] ?? 'yyyy/MM/dd',
      timeFormat: settingsMap['timeFormat'] ?? 'HH:mm',
    );
    
    return BackupData(
      version: AppConstants.version,
      exportDate: DateTime.now(),
      transactions: transactions,
      employees: employees,
      salarySheets: salarySheets,
      settings: settings,
    );
  }

  Future<void> importAllData(BackupData backupData) async {
    final db = await database;
    
    await db.transaction((txn) async {
      // مسح البيانات الحالية
      await txn.delete(AppConstants.tableTransactions);
      await txn.delete('${AppConstants.tableSalarySheets}_items');
      await txn.delete(AppConstants.tableSalarySheets);
      await txn.delete(AppConstants.tableEmployees);
      await txn.delete(AppConstants.tableSettings);
      
      // إدراج المعاملات
      for (final transaction in backupData.transactions) {
        await txn.insert(
          AppConstants.tableTransactions,
          transaction.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      
      // إدراج الموظفين
      for (final employee in backupData.employees) {
        await txn.insert(
          AppConstants.tableEmployees,
          employee.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
      
      // إدراج أوراق الرواتب
      for (final sheet in backupData.salarySheets) {
        final sheetId = await txn.insert(
          AppConstants.tableSalarySheets,
          sheet.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
        
        for (final item in sheet.items) {
          await txn.insert(
            '${AppConstants.tableSalarySheets}_items',
            item.copyWith(salarySheetId: sheetId).toMap(),
          );
        }
      }
      
      // إدراج الإعدادات
      for (final entry in backupData.settings.toMap().entries) {
        await txn.insert(
          AppConstants.tableSettings,
          {'key': entry.key, 'value': entry.value.toString()},
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }
    });
  }

  Future<void> close() async {
    final db = _database;
    if (db != null) {
      await db.close();
      _database = null;
    }
  }
}