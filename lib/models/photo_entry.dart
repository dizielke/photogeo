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

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'session_id': sessionId,
      'sequence_number': sequenceNumber,
      'timestamp': timestamp.toUtc().toIso8601String(),
      'latitude': latitude,
      'longitude': longitude,
      'altitude': altitude,
      'accuracy': accuracy,
      'azimuth': azimuth,
      'notes': notes,
    };
  }

  factory PhotoEntry.fromMap(Map<String, Object?> map) {
    return PhotoEntry(
      id: map['id'] as String,
      sessionId: map['session_id'] as String,
      sequenceNumber: map['sequence_number'] as int,
      timestamp: DateTime.parse(map['timestamp'] as String),
      latitude: (map['latitude'] as num).toDouble(),
      longitude: (map['longitude'] as num).toDouble(),
      altitude: (map['altitude'] as num?)?.toDouble(),
      accuracy: (map['accuracy'] as num?)?.toDouble(),
      azimuth: (map['azimuth'] as num?)?.toDouble(),
      notes: map['notes'] as String?,
    );
  }
}
