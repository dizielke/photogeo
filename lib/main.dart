import 'package:flutter/material.dart';

import 'database/app_database.dart';
import 'screens/session_list_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppDatabase.instance.database;

  runApp(const PhotoGeoApp());
}

class PhotoGeoApp extends StatelessWidget {
  const PhotoGeoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhotoGeo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const SessionListScreen(),
    );
  }
}
