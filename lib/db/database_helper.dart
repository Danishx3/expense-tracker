import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/transaction.dart';
import '../models/trip.dart';
import '../models/trip_member.dart';
import '../models/trip_expense.dart';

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
      version: 2,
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
  }

  Future _upgradeDB(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      const idType = 'TEXT PRIMARY KEY';
      const textType = 'TEXT NOT NULL';
      const realType = 'REAL NOT NULL';
      const intType = 'INTEGER NOT NULL';
      await _createTripTables(db, idType, textType, realType, intType);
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
}
