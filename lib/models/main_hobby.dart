class MainHobby {
  final int? id;
  final String name;
  final int duration; // dakika
  final double importance; // 1-5, can have 0.5 decrements
  final int targetRepeat; // haftalık hedef
  final int repeatImportance; // 1-3
  final String? location;
  final int energy; // 1-3

  const MainHobby({
    this.id,
    required this.name,
    required this.duration,
    required this.importance,
    required this.targetRepeat,
    required this.repeatImportance,
    this.location,
    required this.energy,
  });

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
    };
  }

  factory MainHobby.fromMap(Map<String, dynamic> map) {
    return MainHobby(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      duration: map['duration']?.toInt() ?? 0,
      importance: map['importance']?.toDouble() ?? 1.0,
      targetRepeat: map['target_repeat']?.toInt() ?? 1,
      repeatImportance: map['repeat_importance']?.toInt() ?? 1,
      location: map['location'],
      energy: map['energy']?.toInt() ?? 1,
    );
  }

  MainHobby copyWith({
    int? id,
    String? name,
    int? duration,
    double? importance,
    int? targetRepeat,
    int? repeatImportance,
    String? location,
    int? energy,
  }) {
    return MainHobby(
      id: id ?? this.id,
      name: name ?? this.name,
      duration: duration ?? this.duration,
      importance: importance ?? this.importance,
      targetRepeat: targetRepeat ?? this.targetRepeat,
      repeatImportance: repeatImportance ?? this.repeatImportance,
      location: location ?? this.location,
      energy: energy ?? this.energy,
    );
  }

  @override
  String toString() {
    return 'MainHobby(id: $id, name: $name, duration: $duration, importance: $importance, targetRepeat: $targetRepeat, repeatImportance: $repeatImportance, location: $location, energy: $energy)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is MainHobby &&
      other.id == id &&
      other.name == name &&
      other.duration == duration &&
      other.importance == importance &&
      other.targetRepeat == targetRepeat &&
      other.repeatImportance == repeatImportance &&
      other.location == location &&
      other.energy == energy;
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
      energy.hashCode;
  }
}
