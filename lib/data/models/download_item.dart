enum DownloadStatus {
  queued,
  downloading,
  paused,
  completed,
  cancelled,
  failed,
}

class DownloadItem {
  const DownloadItem({
    required this.id,
    required this.name,
    required this.description,
    required this.fileSize,
    required this.progress,
    required this.status,
    required this.speed,
    required this.source,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String name;
  final String description;
  final int fileSize;
  final double progress;
  final DownloadStatus status;
  final int speed;
  final String source;
  final DateTime createdAt;
  final DateTime? completedAt;

  DownloadItem copyWith({
    String? name,
    String? description,
    int? fileSize,
    double? progress,
    DownloadStatus? status,
    int? speed,
    String? source,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return DownloadItem(
      id: id,
      name: name ?? this.name,
      description: description ?? this.description,
      fileSize: fileSize ?? this.fileSize,
      progress: (progress ?? this.progress).clamp(0, 1),
      status: status ?? this.status,
      speed: speed ?? this.speed,
      source: source ?? this.source,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : completedAt ?? this.completedAt,
    );
  }

  Map<String, Object?> toMap() => {
    'id': id,
    'name': name,
    'description': description,
    'file_size': fileSize,
    'progress': progress,
    'status': status.name,
    'speed': speed,
    'source': source,
    'created_at': createdAt.toIso8601String(),
    'completed_at': completedAt?.toIso8601String(),
  };

  factory DownloadItem.fromMap(Map<String, Object?> map) {
    return DownloadItem(
      id: map['id']! as String,
      name: map['name']! as String,
      description: map['description'] as String? ?? '',
      fileSize: map['file_size']! as int,
      progress: (map['progress']! as num).toDouble().clamp(0, 1),
      status: DownloadStatus.values.firstWhere(
        (status) => status.name == map['status'],
        orElse: () => DownloadStatus.failed,
      ),
      speed: map['speed'] as int? ?? 0,
      source: map['source'] as String? ?? '',
      createdAt: DateTime.parse(map['created_at']! as String),
      completedAt: map['completed_at'] == null
          ? null
          : DateTime.parse(map['completed_at']! as String),
    );
  }
}
