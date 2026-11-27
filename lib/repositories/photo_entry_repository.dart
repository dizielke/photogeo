import 'package:uuid/uuid.dart';

import '../database/app_database.dart';
import '../models/photo_entry.dart';

class PhotoEntryRepository {
  final AppDatabase _db = AppDatabase.instance;
  final Uuid _uuid = const Uuid();

  Future<PhotoEntry> createEntry({
    required String sessionId,
    required double latitude,
    required double longitude,
    double? altitude,
    double? accuracy,
    double? azimuth,
    String? notes,
  }) async {
    final db = await _db.database;

    return db.transaction((txn) async {
      final rows = await txn.rawQuery(
        '''
        SELECT COALESCE(MAX(sequence_number), 0) + 1
          AS next_number
        FROM photo_entries
        WHERE session_id = ?
        ''',
        [sessionId],
      );

      final sequenceNumber = rows.first['next_number'] as int;

      final entry = PhotoEntry(
        id: _uuid.v4(),
        sessionId: sessionId,
        sequenceNumber: sequenceNumber,
        timestamp: DateTime.now().toUtc(),
        latitude: latitude,
        longitude: longitude,
        altitude: altitude,
        accuracy: accuracy,
        azimuth: azimuth,
        notes: notes,
      );

      await txn.insert('photo_entries', entry.toMap());

      return entry;
    });
  }

  Future<List<PhotoEntry>> getEntries(String sessionId) async {
    final db = await _db.database;

    final rows = await db.query(
      'photo_entries',
      where: 'session_id = ?',
      whereArgs: [sessionId],
      orderBy: 'sequence_number ASC',
    );

    return rows.map(PhotoEntry.fromMap).toList();
  }

  Future<void> deleteEntry(String id) async {
    final db = await _db.database;

    await db.delete(
      'photo_entries',
      where: 'id = ?',
      whereArgs: [id],
    );
  }
}
