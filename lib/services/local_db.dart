import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/wallet_card.dart';

class LocalDb {
  LocalDb._();
  static final instance = LocalDb._();
  Database? _db;
  Future<Database> get database async {
    if (_db != null) return _db!;
    final path = join(await getDatabasesPath(), 'kt_wallet.db');
    _db = await openDatabase(path, version: 1, onCreate: (db, _) async {
      await db.execute('''CREATE TABLE cards(
        id TEXT PRIMARY KEY, title TEXT, category TEXT, holderName TEXT, idNumber TEXT,
        issueDate TEXT, expiryDate TEXT, notes TEXT, frontPath TEXT, backPath TEXT,
        frontDriveFileId TEXT, backDriveFileId TEXT, favorite INTEGER,
        createdAt TEXT, updatedAt TEXT)''');
    });
    return _db!;
  }
  Future<List<WalletCard>> all() async {
    final rows = await (await database).query('cards', orderBy: 'updatedAt DESC');
    return rows.map(WalletCard.fromMap).toList();
  }
  Future<void> save(WalletCard card) async => (await database).insert('cards', card.toMap(), conflictAlgorithm: ConflictAlgorithm.replace);
  Future<void> delete(String id) async => (await database).delete('cards', where: 'id=?', whereArgs: [id]);
}
