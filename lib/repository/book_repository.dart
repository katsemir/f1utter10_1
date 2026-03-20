import '../db/database_helper.dart';
import '../models/book.dart';
import 'package:sqflite/sqflite.dart';

class BookRepository {
  final dbHelper = DatabaseHelper.instance;

  Future<int> insert(Book book) async {
    final db = await dbHelper.database;
    return db.insert('books', book.toMap());
  }

  Future<List<Book>> getAll() async {
    final db = await dbHelper.database;
    final maps = await db.query('books', orderBy: 'addedDate DESC');
    return maps.map((e) => Book.fromMap(e)).toList();
  }

  Future<List<Book>> searchByAuthor(String author) async {
    final db = await dbHelper.database;
    final maps = await db.query(
      'books',
      where: 'author LIKE ?',
      whereArgs: ['%$author%'],
    );
    return maps.map((e) => Book.fromMap(e)).toList();
  }

  Future<int> updateReadStatus(int id, bool isRead) async {
    final db = await dbHelper.database;
    return db.update(
      'books',
      {'isRead': isRead ? 1 : 0},
      where: 'id = ?',
      whereArgs: [id],
    );
  }

  Future<int> delete(int id) async {
    final db = await dbHelper.database;
    return db.delete('books', where: 'id = ?', whereArgs: [id]);
  }

  Future<Map<String, int>> getStats() async {
    final db = await dbHelper.database;

    final total = Sqflite.firstIntValue(
        await db.rawQuery('SELECT COUNT(*) FROM books')) ??
        0;

    final read = Sqflite.firstIntValue(await db
        .rawQuery('SELECT COUNT(*) FROM books WHERE isRead = 1')) ??
        0;

    return {'total': total, 'read': read};
  }
}