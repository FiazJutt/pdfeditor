import 'package:flutter/material.dart';
import '../../model/pdf_model.dart';
import 'package:path/path.dart';
import 'package:path_provider/path_provider.dart';
import 'package:sqflite/sqflite.dart';


class PdfDatabaseHelper {
  // Private constructor to prevent direct instantiation.
  PdfDatabaseHelper._();
  // The single instance of the class.
  static final PdfDatabaseHelper _instance = PdfDatabaseHelper._();
  // Factory constructor to return the single instance.
  factory PdfDatabaseHelper() => _instance;

  static Database? _database;

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final appDir = await getApplicationDocumentsDirectory();
    String path = join(appDir.path, 'pdf_editor.db');

    return await openDatabase(
      path,
      version: 1,
      onCreate: _createTables,
    );
  }

  //* Create tables in the database.
  Future<void> _createTables(Database db, int version) async {
    await db.execute('''
      CREATE TABLE pdf_files(
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        fileName TEXT NOT NULL,
        filePath TEXT NOT NULL,
        createdAt INTEGER NOT NULL,
        fileSize INTEGER NOT NULL
      )
    ''');
  }

  //* Insert a new PDF file into the database.
  Future<int> insertPdfFile(PdfModel pdf) async {
    final db = await database;
    return await db.insert('pdf_files', pdf.toMap());
  }

  //* Get all PDF files from the database.
  Future<List<PdfModel>> getAllPdfFiles() async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query('pdf_files');

    return maps.map((map) => PdfModel.fromMap(map)).toList();
    // return List.generate(maps.length, (i) => PdfModel.fromMap(maps[i]));

  }

  //* Get a specific PDF file by its ID from the database.
  Future<PdfModel?> getPdfFileById(int id) async {
    final db = await database;
    final List<Map<String, dynamic>> maps = await db.query(
      'pdf_files',
      where: 'id = ?',
      whereArgs: [id],
    );

    if (maps.isNotEmpty) {
      return PdfModel.fromMap(maps.first);
    } else {
      return null;
    }
  }

  //* Delete a specific PDF file by its ID from the database.
  Future<int> deletePdfFileById(int id) async {
    final db = await database;
    return await db.delete(
      'pdf_files',
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  //* Close the database connection.
  Future<void> close() async {
    final db = await database;
    db.close();
  }


}