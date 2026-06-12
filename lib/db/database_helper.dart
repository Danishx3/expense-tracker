import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/trip.dart';
import '../models/trip_member.dart';
import '../models/trip_expense.dart';
import '../models/debt.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('transactions.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 5,
      onCreate: _createDB,
      onUpgrade: _upgradeDB,
    );
  }

  Future _createDB(Database db, int version) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const realType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';

    await db.execute('''
CREATE TABLE transactions (
  id $idType,
  title $textType,
  amount $realType,
  date $textType,
  isExpense $intType
  )
''');

    await _createTripTables(db, idType, textType, realType, intType);
    await _createDebtTable(db, idType, textType, realType, intType);
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    const idType = 'TEXT PRIMARY KEY';
    const textType = 'TEXT NOT NULL';
    const textTypeNull = 'TEXT';
    const realType = 'REAL NOT NULL';
    const intType = 'INTEGER NOT NULL';

    if (oldVersion < 2) {
      await _createTripTables(db, idType, textType, realType, intType);
    }
    if (oldVersion < 3) {
      await _createDebtTable(db, idType, textTypeNull, realType, intType);
    }
    if (oldVersion < 4) {
      await db.execute('ALTER TABLE debts ADD COLUMN amountPaid $realType DEFAULT 0.0');
    }
    if (oldVersion < 5) {
      await db.execute('ALTER TABLE debts ADD COLUMN paymentHistory TEXT DEFAULT "[]"');
    }
  }

  Future _createTripTables(Database db, String idType, String textType, String realType, String intType) async {
    await db.execute('''
CREATE TABLE trips (
  id $idType,
  name $textType,
  date $textType
  )
''');

    await db.execute('''
CREATE TABLE trip_members (
  id $idType,
  tripId $textType,
  name $textType,
  isSettled $intType
  )
''');

    await db.execute('''
CREATE TABLE trip_expenses (
  id $idType,
  tripId $textType,
  memberId $textType,
  amount $realType,
  description $textType,
  date $textType
  )
''');
  }

  Future _createDebtTable(Database db, String idType, String textTypeNull, String realType, String intType) async {
    await db.execute('''
CREATE TABLE debts (
  id $idType,
  personName TEXT NOT NULL,
  description $textTypeNull,
  amount $realType,
  amountPaid $realType DEFAULT 0.0,
  isOwedToMe $intType,
  date TEXT NOT NULL,
  isSettled $intType,
  paymentHistory TEXT DEFAULT "[]"
  )
''');
  }

  // --- Personal Transactions ---
  Future<void> insertTransaction(TransactionModel transaction) async {
    final db = await instance.database;
    final id = transaction.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final transactionToInsert = transaction.copyWith(id: id);
    
    await db.insert(
      'transactions',
      transactionToInsert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TransactionModel>> getTransactions({DateTime? startDate, DateTime? endDate}) async {
    final db = await instance.database;

    String? whereClause;
    List<dynamic>? whereArgs;

    if (startDate != null && endDate != null) {
      whereClause = 'date >= ? AND date <= ?';
      whereArgs = [
        startDate.toIso8601String(),
        endDate.toIso8601String(),
      ];
    }

    final maps = await db.query(
      'transactions',
      where: whereClause,
      whereArgs: whereArgs,
      orderBy: 'date DESC',
    );

    return maps.map((map) => TransactionModel.fromMap(map)).toList();
  }

  Future<void> deleteTransaction(String id) async {
    final db = await instance.database;
    await db.delete(
      'transactions',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Trips ---
  Future<void> insertTrip(TripModel trip) async {
    final db = await instance.database;
    final id = trip.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final tripToInsert = trip.copyWith(id: id);
    
    await db.insert(
      'trips',
      tripToInsert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TripModel>> getTrips() async {
    final db = await instance.database;
    final maps = await db.query('trips', orderBy: 'date DESC');
    return maps.map((map) => TripModel.fromMap(map)).toList();
  }

  Future<void> updateTrip(TripModel trip) async {
    final db = await instance.database;
    await db.update(
      'trips',
      trip.toMap(),
      where: 'id = ?',
      whereArgs: [trip.id],
    );
  }

  Future<void> deleteTrip(String tripId) async {
    final db = await instance.database;
    // Delete associated expenses
    await db.delete('trip_expenses', where: 'tripId = ?', whereArgs: [tripId]);
    // Delete associated members
    await db.delete('trip_members', where: 'tripId = ?', whereArgs: [tripId]);
    // Delete trip
    await db.delete('trips', where: 'id = ?', whereArgs: [tripId]);
  }

  // --- Trip Members ---
  Future<void> insertTripMember(TripMemberModel member) async {
    final db = await instance.database;
    final id = member.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final memberToInsert = member.copyWith(id: id);
    
    await db.insert(
      'trip_members',
      memberToInsert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TripMemberModel>> getTripMembers(String tripId) async {
    final db = await instance.database;
    final maps = await db.query('trip_members', where: 'tripId = ?', whereArgs: [tripId]);
    return maps.map((map) => TripMemberModel.fromMap(map)).toList();
  }

  Future<void> updateTripMemberSettledStatus(String id, bool isSettled) async {
    final db = await instance.database;
    await db.update(
      'trip_members',
      {'isSettled': isSettled ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> updateTripMemberName(String id, String newName) async {
    final db = await instance.database;
    await db.update(
      'trip_members',
      {'name': newName},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<void> deleteTripMember(String memberId) async {
    final db = await instance.database;
    // Delete associated expenses
    await db.delete('trip_expenses', where: 'memberId = ?', whereArgs: [memberId]);
    // Delete member
    await db.delete('trip_members', where: 'id = ?', whereArgs: [memberId]);
  }

  // --- Trip Expenses ---
  Future<void> insertTripExpense(TripExpenseModel expense) async {
    final db = await instance.database;
    final id = expense.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final expenseToInsert = expense.copyWith(id: id);
    
    await db.insert(
      'trip_expenses',
      expenseToInsert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<TripExpenseModel>> getTripExpenses(String tripId) async {
    final db = await instance.database;
    final maps = await db.query('trip_expenses', where: 'tripId = ?', whereArgs: [tripId], orderBy: 'date DESC');
    return maps.map((map) => TripExpenseModel.fromMap(map)).toList();
  }

  Future<void> updateTripExpense(TripExpenseModel expense) async {
    final db = await instance.database;
    await db.update(
      'trip_expenses',
      expense.toMap(),
      where: 'id = ?',
      whereArgs: [expense.id],
    );
  }

  Future<void> deleteTripExpense(String id) async {
    final db = await instance.database;
    await db.delete(
      'trip_expenses',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  // --- Debts ---
  Future<void> insertDebt(DebtModel debt) async {
    final db = await instance.database;
    final id = debt.id ?? DateTime.now().millisecondsSinceEpoch.toString();
    final debtToInsert = debt.copyWith(id: id);
    
    await db.insert(
      'debts',
      debtToInsert.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<List<DebtModel>> getDebts() async {
    final db = await instance.database;
    final maps = await db.query('debts', orderBy: 'date DESC');
    return maps.map((map) => DebtModel.fromMap(map)).toList();
  }

  Future<void> updateDebt(DebtModel debt) async {
    final db = await instance.database;
    await db.update(
      'debts',
      debt.toMap(),
      where: 'id = ?',
      whereArgs: [debt.id],
    );
  }

  Future<void> deleteDebt(String id) async {
    final db = await instance.database;
    await db.delete(
      'debts',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}

