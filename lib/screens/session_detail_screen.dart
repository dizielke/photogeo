import 'package:flutter/material.dart';

import '../models/photo_session.dart';
import '../models/photo_entry.dart';
import '../repositories/photo_entry_repository.dart';
import 'capture_screen.dart';

class SessionDetailScreen extends StatefulWidget {
  final PhotoSession session;

  const SessionDetailScreen({super.key, required this.session});

  @override
  State<SessionDetailScreen> createState() => _SessionDetailScreenState();
}

class _SessionDetailScreenState extends State<SessionDetailScreen> {
  final PhotoEntryRepository _repository = PhotoEntryRepository();

  List<PhotoEntry> _entries = [];
  bool _isLoading = true;

  // Lifecycle

  @override
  void initState() {
    super.initState();
    _loadEntries();
  }

  // Load entries

  Future<void> _loadEntries() async {
    final entries = await _repository.getEntries(widget.session.id);

    if (!mounted) return;

    setState(() {
      _entries = entries;
      _isLoading = false;
    });
  }

  // Navigation

  Future<void> _openCaptureScreen() async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => CaptureScreen(session: widget.session),
      ),
    );

    if (!mounted) return;

    await _loadEntries();
  }

  // User interface

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.session.name)),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _entries.isEmpty
          ? const Center(child: Text('No entries available'))
          : ListView.builder(
              itemCount: _entries.length,
              itemBuilder: (context, index) {
                final entry = _entries[index];

                return ListTile(
                  leading: const Icon(Icons.location_on_outlined),
                  title: Text('Entry ${entry.sequenceNumber}'),
                  subtitle: Text(
                    '${entry.latitude.toStringAsFixed(6)}, '
                    '${entry.longitude.toStringAsFixed(6)}',
                  ),
                  trailing: Text(
                    '${entry.azimuth?.toStringAsFixed(1) ?? "—"}°',
                  ),
                );
              },
            ),
      floatingActionButton: widget.session.isClosed
          ? null
          : FloatingActionButton(
              onPressed: _openCaptureScreen,
              tooltip: 'Capture entry',
              child: const Icon(Icons.add),
            ),
    );
  }
}
