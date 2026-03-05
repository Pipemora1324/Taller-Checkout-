import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/payment_card_model.dart';

class DatabaseService {
  static final DatabaseService instance = DatabaseService._init();
  static Database? _database;
  DatabaseService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('payments.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);
    return await openDatabase(path, version: 1, onCreate: _createDB);
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE cards (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        cardNumber TEXT,
        expiryDate TEXT,
        cvv TEXT,
        cardHolder TEXT
      )
    ''');
  }

  Future<void> saveCard(PaymentCard card) async {
    final db = await instance.database;
    await db.insert('cards', card.toMap());
  }

  Future<PaymentCard?> getCard() async {
    final db = await instance.database;
    // CAMBIO CLAVE: Ordenar por ID DESC para traer la tarjeta más RECIENTE
    final maps = await db.query('cards', orderBy: 'id DESC', limit: 1);

    if (maps.isNotEmpty) {
      return PaymentCard.fromMap(maps.first);
    }
    return null;
  }
}