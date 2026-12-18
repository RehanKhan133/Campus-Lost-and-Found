import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';
import '../models/item_model.dart';

class LostFoundDb {
  static final LostFoundDb instance = LostFoundDb._internal();
  LostFoundDb._internal();

  static Database? _db;
  static final List<ItemModel> _webItems = List<ItemModel>.from(kDummyItems);

  Future<Database> get database async {
    if (_db != null) return _db!;
    _db = await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, 'dhamtor_lost_found.db');

    return openDatabase(
      path,
      version: 1,
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE items(
            id TEXT PRIMARY KEY,
            title TEXT NOT NULL,
            author TEXT NOT NULL,
            status TEXT NOT NULL,
            zone TEXT NOT NULL,
            time TEXT NOT NULL,
            imageUrl TEXT,
            imagePath TEXT,
            description TEXT,
            category TEXT,
            copies INTEGER,
            year INTEGER,
            addedOn TEXT,
            updatedOn TEXT
          )
        ''');

        for (final item in kDummyItems) {
          await db.insert(
            'items',
            item.toMap(),
            conflictAlgorithm: ConflictAlgorithm.replace,
          );
        }
      },
    );
  }

  Future<List<ItemModel>> getItems() async {
    if (kIsWeb) {
      final copy = List<ItemModel>.from(_webItems);
      copy.sort((a, b) {
        final aDate = a.addedOn ?? DateTime.fromMillisecondsSinceEpoch(0);
        final bDate = b.addedOn ?? DateTime.fromMillisecondsSinceEpoch(0);
        return bDate.compareTo(aDate);
      });
      return copy;
    }

    final db = await database;
    final rows = await db.query('items', orderBy: 'addedOn DESC');
    return rows.map((r) => ItemModel.fromMap(r)).toList();
  }

  Future<void> insertItem(ItemModel item) async {
    if (kIsWeb) {
      _webItems.removeWhere((existing) => existing.id == item.id);
      _webItems.insert(0, item);
      return;
    }

    final db = await database;
    await db.insert(
      'items',
      item.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> updateItem(ItemModel item) async {
    if (kIsWeb) {
      final index = _webItems.indexWhere((existing) => existing.id == item.id);
      if (index != -1) {
        _webItems[index] = item;
      } else {
        _webItems.insert(0, item);
      }
      return;
    }

    final db = await database;
    await db.update(
      'items',
      item.toMap(),
      where: 'id = ?',
      whereArgs: [item.id],
    );
  }

  Future<void> deleteItem(String id) async {
    if (kIsWeb) {
      _webItems.removeWhere((existing) => existing.id == id);
      return;
    }

    final db = await database;
    await db.delete(
      'items',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}