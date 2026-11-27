import 'package:flutter/material.dart';

import 'session_detail_screen.dart';
import '../models/photo_session.dart';
import '../repositories/session_repository.dart';

class SessionListScreen extends StatefulWidget {
  const SessionListScreen({super.key});

  @override
  State<SessionListScreen> createState() => _SessionListScreenState();
}

class _SessionListScreenState extends State<SessionListScreen> {
  final SessionRepository _repository = SessionRepository();

  List<PhotoSession> _sessions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadSessions();
  }

  Future<void> _loadSessions() async {
    final sessions = await _repository.getSessions();

    if (!mounted) return;

    setState(() {
      _sessions = sessions;
      _isLoading = false;
    });
  }

  Future<void> _createSession() async {
    String name = '';

    final result = await showDialog<String>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('New session'),
          content: TextField(
            autofocus: true,
            decoration: const InputDecoration(labelText: 'Name'),
            onChanged: (value) => name = value,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            TextButton(
              onPressed: () => Navigator.pop(context, name.trim()),
              child: const Text('Create'),
            ),
          ],
        );
      },
    );

    if (result == null || result.isEmpty || !mounted) return;

    await _repository.createSession(name: result);
    await _loadSessions();
  }

  Future<void> _openSession(PhotoSession session) async {
    await Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => SessionDetailScreen(session: session),
      ),
    );

    if (!mounted) return;

    await _loadSessions();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('PhotoGeo')),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _sessions.isEmpty
          ? const Center(child: Text('No sessions available'))
          : ListView.builder(
              itemCount: _sessions.length,
              itemBuilder: (context, index) {
                final session = _sessions[index];

                return ListTile(
                  leading: const Icon(Icons.folder_outlined),
                  title: Text(session.name),
                  subtitle: Text(session.isClosed ? 'Closed' : 'Open'),
                  trailing: const Icon(Icons.chevron_right),
                  onTap: () => _openSession(session),
                );
              },
            ),
      floatingActionButton: FloatingActionButton(
        onPressed: _createSession,
        child: const Icon(Icons.add),
      ),
    );
  }
}
