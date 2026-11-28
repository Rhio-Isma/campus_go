class ActivityModel {
  final String id;
  final String title;
  final bool isCompleted;
  final bool isSynced;
  final String createdAt;
  const ActivityModel({
    required this.id,
    required this.title,
    this.isCompleted = false,
    this.isSynced = false,
    required this.createdAt,
  });
  // Membuat salinan objek dengan nilai baru (Immutability)
  ActivityModel copyWith({
    String? id,
    String? title,
    bool? isCompleted,
    bool? isSynced,
    String? createdAt,
  }) {
    return ActivityModel(
      id: id ?? this.id,
      title: title ?? this.title,
      isCompleted: isCompleted ?? this.isCompleted,
      isSynced: isSynced ?? this.isSynced,
      createdAt: createdAt ?? this.createdAt,
    );
  }
  // Konversi dari Map Local AsyncStorage ke Object Dart
  factory ActivityModel.fromJson(Map<String, dynamic> json) {
    return ActivityModel(
      id: json['id'] as String,
      title: json['title'] as String,
      isCompleted: json['isCompleted'] as bool? ?? false,
      isSynced: json['isSynced'] as bool? ?? false,
      createdAt: json['createdAt'] as String,
    );
  }
  // Konversi dari Object Dart ke Map Local AsyncStorage
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'isCompleted': isCompleted,
      'isSynced': isSynced,
      'createdAt': createdAt,
    };
  }
  // Konversi dari Row Database Supabase ke Object Dart
  factory ActivityModel.fromSupabaseMap(Map<String, dynamic> map) {
    return ActivityModel(
      id: map['id'] as String,
      title: map['title'] as String,
      isCompleted: map['is_completed'] as bool? ?? false,
      isSynced: true, // Data yang berasal dari cloud otomatis berstatus synced
      createdAt: map['created_at'] as String,
    );
  }
  // Konversi dari Object Dart ke Format Kolom Tabel Supabase
  Map<String, dynamic> toSupabaseMap() {
    return {
      'id': id,
      'title': title,
      'is_completed': isCompleted,
      'created_at': createdAt,
    };
  }
}