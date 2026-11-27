import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../models/photo_session.dart';

class SessionRepository {
  final AppDatabase _db = AppDatabase.instance;
  final Uuid _uuid = const Uuid();

  Future<PhotoSession> createSession({
    required String name,
    String? description,
  }) async {
    final session = PhotoSession(
      id: _uuid.v4(),
      name: name,
      description: description,
      createdAt: DateTime.now().toUtc(),
    );

    final db = await _db.database;

    await db.insert('photo_sessions', session.toMap());

    return session;
  }

  Future<List<PhotoSession>> getSessions() async {
    final db = await _db.database;

    final rows = await db.query('photo_sessions', orderBy: 'created_at DESC');

    return rows.map(PhotoSession.fromMap).toList();
  }

  Future<PhotoSession?> getSession(String id) async {
    final db = await _db.database;

    final rows = await db.query(
      'photo_sessions',
      where: 'id = ?',
      whereArgs: [id],
      limit: 1,
    );

    if (rows.isEmpty) return null;

    return PhotoSession.fromMap(rows.first);
  }

  Future<void> updateSession(PhotoSession session) async {
    final db = await _db.database;

    await db.update(
      'photo_sessions',
      session.toMap(),
      where: 'id = ?',
      whereArgs: [session.id],
    );
  }

  Future<void> deleteSession(String id) async {
    final db = await _db.database;

    await db.delete('photo_sessions', where: 'id = ?', whereArgs: [id]);
  }

  Future<void> closeSession(String id) async {
    final db = await _db.database;

    await db.update(
      'photo_sessions',
      {'closed_at': DateTime.now().toUtc().toIso8601String()},
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
