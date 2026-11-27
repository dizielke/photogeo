class PhotoEntry {
  final String id;
  final String sessionId;
  final int sequenceNumber;
  final DateTime timestamp;
  final double latitude;
  final double longitude;
  final double? altitude;
  final double? accuracy;
  final double? azimuth;
  final String? notes;

  const PhotoEntry({
    required this.id,
    required this.sessionId,
    required this.sequenceNumber,
    required this.timestamp,
    required this.latitude,
    required this.longitude,
    this.altitude,
    this.accuracy,
    this.azimuth,
    this.notes,
  });
}
