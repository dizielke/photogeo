import 'dart:async';
import 'dart:math';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rotation_sensor/flutter_rotation_sensor.dart';
import 'package:geolocator/geolocator.dart';

import '../models/photo_session.dart';
import '../repositories/photo_entry_repository.dart';

class CaptureScreen extends StatefulWidget {
  final PhotoSession session;

  const CaptureScreen({super.key, required this.session});

  @override
  State<CaptureScreen> createState() => _CaptureScreenState();
}

class _CaptureScreenState extends State<CaptureScreen> {
  final PhotoEntryRepository _repository = PhotoEntryRepository();

  static const _geomagneticChannel = MethodChannel('photogeo/geomagnetic');

  // Position
  double? _latitude;
  double? _longitude;
  double? _altitude;
  double? _accuracy;

  // Orientation
  double? _azimuth;
  double? _declination;

  // Subscriptions
  StreamSubscription<Position>? _positionSubscription;
  StreamSubscription<OrientationEvent>? _orientationSubscription;

  // State
  bool _isSaving = false;

  // Getters

  double? get _trueAzimuth {
    if (_azimuth == null || _declination == null) {
      return null;
    }

    return (_azimuth! + _declination!) % 360;
  }

  bool get _canCapture =>
      _latitude != null &&
      _longitude != null &&
      _trueAzimuth != null &&
      !_isSaving &&
      !widget.session.isClosed;

  // Lifecycle

  @override
  void initState() {
    super.initState();

    _requestLocationPermission();
    _startOrientationStream();
  }

  @override
  void dispose() {
    _positionSubscription?.cancel();
    _orientationSubscription?.cancel();

    super.dispose();
  }

  // Permissions

  Future<void> _requestLocationPermission() async {
    if (!await Geolocator.isLocationServiceEnabled()) {
      return;
    }

    var permission = await Geolocator.checkPermission();

    if (permission == LocationPermission.denied) {
      permission = await Geolocator.requestPermission();
    }

    if (permission == LocationPermission.denied ||
        permission == LocationPermission.deniedForever) {
      return;
    }

    if (!mounted) return;

    _startPositionStream();
  }

  // Geomagnetic declination

  Future<double?> _getDeclination(Position position) async {
    return _geomagneticChannel.invokeMethod<double>('getDeclination', {
      'latitude': position.latitude,
      'longitude': position.longitude,
      'altitude': position.altitude,
    });
  }

  // Position stream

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

  // Orientation stream

  void _startOrientationStream() {
    _orientationSubscription = RotationSensor.orientationStream.listen((event) {
      if (!mounted) return;

      setState(() {
        _azimuth = (event.eulerAngles.azimuth * 180 / pi) % 360;
      });
    });
  }

  // Capture

  Future<void> _captureEntry() async {
    if (!_canCapture) return;

    setState(() {
      _isSaving = true;
    });

    try {
      final entry = await _repository.createEntry(
        sessionId: widget.session.id,
        latitude: _latitude!,
        longitude: _longitude!,
        altitude: _altitude,
        accuracy: _accuracy,
        azimuth: _trueAzimuth!,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Entry ${entry.sequenceNumber} captured')),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context)
          .showSnackBar(SnackBar(content: Text('Capture failed: $error')));
    } finally {
      if (mounted) {
        setState(() {
          _isSaving = false;
        });
      }
    }
  }

  // User interface

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text(widget.session.name)),
      body: Center(
        child: Column(
          mainAxisAlignment: .center,
          children: [
            Text(
              '${_trueAzimuth?.toStringAsFixed(1) ?? "—"}°',
              style: const TextStyle(fontSize: 64),
            ),
            const Text('True North'),

            const SizedBox(height: 32),

            Text('Latitude: ${_latitude?.toStringAsFixed(6) ?? "—"}'),
            Text('Longitude: ${_longitude?.toStringAsFixed(6) ?? "—"}'),
            Text('Altitude: ${_altitude?.toStringAsFixed(2) ?? "—"} m'),
            Text('Accuracy: ${_accuracy?.toStringAsFixed(2) ?? "—"} m'),
            Text('Magnetic Azimuth: ${_azimuth?.toStringAsFixed(2) ?? "—"}°'),
            Text('Declination: ${_declination?.toStringAsFixed(2) ?? "—"}°'),

            const SizedBox(height: 32),

            FilledButton.icon(
              onPressed: _canCapture ? _captureEntry : null,
              icon: const Icon(Icons.add_location_alt_outlined),
              label: Text(_isSaving ? 'Saving...' : 'Capture'),
            ),
          ],
        ),
      ),
    );
  }
}
