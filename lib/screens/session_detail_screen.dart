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

  Future<void> _deleteEntry(PhotoEntry entry) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Delete entry'),
        content: Text('Delete entry ${entry.sequenceNumber}?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('Cancel'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    await _repository.deleteEntry(entry.id);
    await _loadEntries();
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
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text('${entry.azimuth?.toStringAsFixed(1) ?? "—"}°'),
                      PopupMenuButton<String>(
                        onSelected: (value) {
                          if (value == 'delete') {
                            _deleteEntry(entry);
                          }
                        },
                        itemBuilder: (context) => [
                          const PopupMenuItem(
                            value: 'delete',
                            child: Text('Delete'),
                          ),
                        ],
                      ),
                    ],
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
