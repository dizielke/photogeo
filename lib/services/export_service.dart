import 'dart:convert';
import 'dart:typed_data';

import 'package:public_file_saver/public_file_saver.dart';

import '../models/photo_session.dart';
import '../repositories/photo_entry_repository.dart';

class ExportService {
  final PhotoEntryRepository _repository = PhotoEntryRepository();
  final PublicFileSaver _fileSaver = PublicFileSaver();

  Future<void> exportSession(PhotoSession session) async {
    final entries = await _repository.getEntries(session.id);

    final data = {
      'schema_version': 1,
      ...session.toMap(),
      'entries': entries.map((entry) => entry.toMap()).toList(),
    };

    final json = const JsonEncoder.withIndent('  ').convert(data);

    final result = await _fileSaver.save(
      bytes: Uint8List.fromList(utf8.encode(json)),
      fileName: '${session.id}.json',
      mimeType: 'application/json',
      subDir: 'PhotoGeo',
    );

    if (result == null || !result.isSuccess) {
      throw Exception('Export failed');
    }
  }
}
