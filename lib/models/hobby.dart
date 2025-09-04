class Hobby {
  final int? id;
  final String name;
  final int duration; // dakika
  final int importance; // 1-5
  final int targetRepeat; // haftalık hedef tekrar
  final int repeatImportance; // 1-3
  final String? location;
  final int energy; // 1-3
  final int totalDuration; // otomatik hesaplanan toplam süre

  const Hobby({
    this.id,
    required this.name,
    required this.duration,
    required this.importance,
    required this.targetRepeat,
    required this.repeatImportance,
    this.location,
    required this.energy,
    this.totalDuration = 0,
  });

  // SQLite için Map'e dönüştürme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'duration': duration,
      'importance': importance,
      'target_repeat': targetRepeat,
      'repeat_importance': repeatImportance,
      'location': location,
      'energy': energy,
      'total_duration': totalDuration,
    };
  }

  // Map'ten Hobby oluşturma
  factory Hobby.fromMap(Map<String, dynamic> map) {
    return Hobby(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      duration: map['duration']?.toInt() ?? 0,
      importance: map['importance']?.toInt() ?? 1,
      targetRepeat: map['target_repeat']?.toInt() ?? 1,
      repeatImportance: map['repeat_importance']?.toInt() ?? 1,
      location: map['location'],
      energy: map['energy']?.toInt() ?? 1,
      totalDuration: map['total_duration']?.toInt() ?? 0,
    );
  }

  // Kopya oluşturma (güncelleme için)
  Hobby copyWith({
    int? id,
    String? name,
    int? duration,
    int? importance,
    int? targetRepeat,
    int? repeatImportance,
    String? location,
    int? energy,
    int? totalDuration,
  }) {
    return Hobby(
      id: id ?? this.id,
      name: name ?? this.name,
      duration: duration ?? this.duration,
      importance: importance ?? this.importance,
      targetRepeat: targetRepeat ?? this.targetRepeat,
      repeatImportance: repeatImportance ?? this.repeatImportance,
      location: location ?? this.location,
      energy: energy ?? this.energy,
      totalDuration: totalDuration ?? this.totalDuration,
    );
  }

  @override
  String toString() {
    return 'Hobby(id: $id, name: $name, duration: $duration, importance: $importance, targetRepeat: $targetRepeat, repeatImportance: $repeatImportance, location: $location, energy: $energy, totalDuration: $totalDuration)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Hobby &&
      other.id == id &&
      other.name == name &&
      other.duration == duration &&
      other.importance == importance &&
      other.targetRepeat == targetRepeat &&
      other.repeatImportance == repeatImportance &&
      other.location == location &&
      other.energy == energy &&
      other.totalDuration == totalDuration;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      name.hashCode ^
      duration.hashCode ^
      importance.hashCode ^
      targetRepeat.hashCode ^
      repeatImportance.hashCode ^
      location.hashCode ^
      energy.hashCode ^
      totalDuration.hashCode;
  }
}
