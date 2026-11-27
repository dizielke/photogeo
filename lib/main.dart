import 'package:flutter/material.dart';

import 'dart:math';
import 'dart:async';

import 'database/app_database.dart';
import 'repositories/session_repository.dart';
import 'screens/session_list_screen.dart';

import 'package:flutter/services.dart';
import 'package:flutter_rotation_sensor/flutter_rotation_sensor.dart';
import 'package:geolocator/geolocator.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  await AppDatabase.instance.database;

  runApp(const PhotoGeoApp());
}

class PhotoGeoApp extends StatelessWidget {
  const PhotoGeoApp({super.key});

  // This widget is the root of your application.
  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'PhotoGeo',
      theme: ThemeData(colorScheme: .fromSeed(seedColor: Colors.deepPurple)),
      home: const SessionListScreen(),
    );
  }
}

class HomePage extends StatefulWidget {
  const HomePage({super.key, required this.title});

  final String title;

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  int _counter = 0;
  double? _latitude;
  double? _longitude;
  double? _altitude;
  double? _azimuth;
  double? _accuracy;
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<OrientationEvent>? _orientationSubscription;
  static const _geomagneticChannel = MethodChannel('photogeo/geomagnetic');
  double? _declination;

  double? get _trueAzimuth {
    if (_azimuth == null || _declination == null) {
      return null;
    }
    return (_azimuth! + _declination!) % 360;
  }

  @override
  void initState() {
    super.initState();
    _requestLocationPermission();
    _startOrientationStream();
  }

  void _incrementCounter() {
    setState(() {
      _counter++;
    });
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _orientationSubscription?.cancel();
    super.dispose();
  }

  void _startPositionStream() {
    _positionSubscription =
        Geolocator.getPositionStream(
          locationSettings: const LocationSettings(
            accuracy: LocationAccuracy.best,
            distanceFilter: 0,
          ),
        ).listen((Position position) async {
          final declination = await _getDeclination(position);

          if (!mounted) return;

          setState(() {
            _latitude = position.latitude;
            _longitude = position.longitude;
            _altitude = position.altitude;
            _accuracy = position.accuracy;
            _declination = declination;
          });
        });
  }

  void _startOrientationStream() {
    _orientationSubscription = RotationSensor.orientationStream.listen((event) {
      if (!mounted) return;

      setState(() {
        _azimuth = (event.eulerAngles.azimuth * 180 / pi) % 360;
      });
    });
  }

  Future<void> _requestLocationPermission() async {
    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    _startPositionStream();
  }

  Future<double?> _getDeclination(Position position) async {
    return _geomagneticChannel.invokeMethod<double>('getDeclination', {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'altitude': position.altitude,
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Theme.of(context).colorScheme.inversePrimary,
        title: Text(widget.title),
      ),
      body: Center(
        child: Column(
          mainAxisAlignment: .spaceEvenly,
          children: <Widget>[
            Text("$_counter"),
            Text('Latitude: ${_latitude?.toStringAsFixed(6) ?? "—"}'),
            Text('Longitude: ${_longitude?.toStringAsFixed(6) ?? "—"}'),
            Text('Altitude: ${_altitude?.toStringAsFixed(2) ?? "—"} m'),
            Text('Accuracy: ${_accuracy?.toStringAsFixed(2) ?? "—"} m'),
            Text('Magnetic Azimuth: ${_azimuth?.toStringAsFixed(2) ?? "—"}°'),
            Text('Declination: ${_declination?.toStringAsFixed(2) ?? "—"}°'),
            Text('True Azimuth: ${_trueAzimuth?.toStringAsFixed(2) ?? "—"}°'),
            const SizedBox(width: 16),
            FloatingActionButton.large(
              onPressed: _incrementCounter,
              tooltip: 'Increment',
              child: const Text("Test"),
            ),
          ],
        ),
      ),
    );
  }
}
