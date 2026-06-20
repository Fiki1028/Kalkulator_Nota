// lib/features/nota_calculator/data/datasources/nota_local_data_source.dart

import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

import '../../domain/entities/nota_entity.dart';
import '../models/nota_model.dart';

abstract class NotaLocalDataSource {
  Future<void> initDatabase();
  Future<int> saveNota(NotaEntity nota);
  Future<List<NotaEntity>> fetchAllNota();
  Future<NotaEntity?> fetchNotaById(int id);
  Future<void> deleteNota(int id);
}

class NotaLocalDataSourceImpl implements NotaLocalDataSource {
  static const String _dbName = 'kalkulatornota.db';
  static const int _dbVersion = 1;
  static const String _tableNota = 'nota';
  static const String _tableNotaItem = 'nota_item';

  Database? _database;

  Future<Database> get _db async {
    _database ??= await _openDatabase();
    return _database!;
  }

  Future<Database> _openDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE $_tableNota (
        id                    INTEGER PRIMARY KEY AUTOINCREMENT,
        nama_pembeli          TEXT    NOT NULL DEFAULT '',
        tanggal               TEXT    NOT NULL,
        subtotal_keseluruhan  REAL    NOT NULL DEFAULT 0.0,
        nilai_ppn             REAL    NOT NULL DEFAULT 0.0,
        grand_total           REAL    NOT NULL DEFAULT 0.0,
        sudah_disimpan        INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE $_tableNotaItem (
        id            INTEGER PRIMARY KEY AUTOINCREMENT,
        nota_id       INTEGER NOT NULL,
        nama_barang   TEXT    NOT NULL,
        jumlah        INTEGER NOT NULL DEFAULT 1,
        harga_satuan  REAL    NOT NULL DEFAULT 0.0,
        subtotal      REAL    NOT NULL DEFAULT 0.0,
        FOREIGN KEY (nota_id) REFERENCES $_tableNota(id) ON DELETE CASCADE
      )
    ''');

    await db.execute(
      'CREATE INDEX idx_nota_item_nota_id ON $_tableNotaItem(nota_id)',
    );
  }

  @override
  Future<void> initDatabase() async {
    await _db;
  }

  @override
  Future<int> saveNota(NotaEntity nota) async {
    final db = await _db;
    final notaModel = NotaModel.fromEntity(nota);

    return db.transaction<int>((txn) async {
      int notaId;

      if (nota.id != null) {
        await txn.update(
          _tableNota,
          notaModel.toMap(),
          where: 'id = ?',
          whereArgs: [nota.id],
        );
        notaId = nota.id!;

        await txn.delete(
          _tableNotaItem,
          where: 'nota_id = ?',
          whereArgs: [notaId],
        );
      } else {
        notaId = await txn.insert(
          _tableNota,
          notaModel.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      for (final item in nota.items) {
        final itemModel = NotaItemModel.fromEntity(
          item.copyWith(notaId: notaId),
        );
        await txn.insert(
          _tableNotaItem,
          itemModel.toMap(),
          conflictAlgorithm: ConflictAlgorithm.replace,
        );
      }

      return notaId;
    });
  }

  @override
  Future<List<NotaEntity>> fetchAllNota() async {
    final db = await _db;

    final notaRows = await db.query(
      _tableNota,
      orderBy: 'id DESC',
    );

    final List<NotaEntity> result = [];

    for (final notaRow in notaRows) {
      final notaId = notaRow['id'] as int;

      final itemRows = await db.query(
        _tableNotaItem,
        where: 'nota_id = ?',
        whereArgs: [notaId],
      );

      final items = itemRows
          .map((row) => NotaItemModel.fromMap(row))
          .toList();

      final model = NotaModel.fromMap(notaRow, items);
      result.add(model.toEntity());
    }

    return result;
  }

  @override
  Future<NotaEntity?> fetchNotaById(int id) async {
    final db = await _db;

    final notaRows = await db.query(
      _tableNota,
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (notaRows.isEmpty) return null;

    final itemRows = await db.query(
      _tableNotaItem,
      where: 'nota_id = ?',
      whereArgs: [id],
    );

    final items = itemRows
        .map((row) => NotaItemModel.fromMap(row))
        .toList();

    final model = NotaModel.fromMap(notaRows.first, items);
    return model.toEntity();
  }

  @override
  Future<void> deleteNota(int id) async {
    final db = await _db;
    await db.transaction((txn) async {
      await txn.delete(
        _tableNotaItem,
        where: 'nota_id = ?',
        whereArgs: [id],
      );
      await txn.delete(
        _tableNota,
        where: 'id = ?',
        whereArgs: [id],
      );
    });
  }
}
