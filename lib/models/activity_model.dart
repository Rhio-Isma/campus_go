class ActivityModel {
  final String id;
  final String title;
  final bool isCompleted;
  final bool isSynced;
  final String createdAt;
  final String? imagePath;
  final double? latitude;
  final double? longitude;

  const ActivityModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.isSynced = false,
    required this.createdAt,
    this.imagePath,
    this.latitude,
    this.longitude,
  });

  ActivityModel copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    bool? isSynced,
    String? createdAt,
    String? imagePath,
    double? latitude,
    double? longitude,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
      imagePath: imagePath ?? this.imagePath,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isSynced: json['isSynced'] as bool? ?? false,
      createdAt: json['createdAt'] as String,
      imagePath: json['imagePath'] as String?,
      latitude: (json['latitude'] as num?)?.toDouble(),
      longitude: (json['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'isSynced': isSynced,
      'createdAt': createdAt,
      'imagePath': imagePath,
      'latitude': latitude,
      'longitude': longitude,
    };
  }

  factory ActivityModel.fromSupabaseMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as String,
      title: map['title'] as String,
      isCompleted: map['is_completed'] as bool? ?? false,
      isSynced: true,
      createdAt: map['created_at'] as String,
      imagePath: map['image_path'] as String?,
      latitude: (map['latitude'] as num?)?.toDouble(),
      longitude: (map['longitude'] as num?)?.toDouble(),
    );
  }

  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'title': title,
      'is_completed': isCompleted,
      'created_at': createdAt,
      'image_path': imagePath,
      'latitude': latitude,
      'longitude': longitude,
    };
  }
}