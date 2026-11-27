class PhotoSession {
  final String id;
  final String name;
  final String? description;
  final DateTime createdAt;
  final DateTime? closedAt;

  const PhotoSession({
    required this.id,
    required this.name,
    this.description,
    required this.createdAt,
    this.closedAt,
  });

  bool get isClosed => closedAt != null;

  Map<String, Object?> toMap() {
    return {
      'id': id,
      'name': name,
      'description': description,
      'created_at': createdAt.toUtc().toIso8601String(),
      'closed_at': closedAt?.toUtc().toIso8601String(),
    };
  }

  factory PhotoSession.fromMap(Map<String, Object?> map) {
    return PhotoSession(
      id: map['id'] as String,
      name: map['name'] as String,
      description: map['description'] as String?,
      createdAt: DateTime.parse(map['created_at'] as String),
      closedAt: map['closed_at'] == null
          ? null
          : DateTime.parse(map['closed_at'] as String),
    );
  }
}
