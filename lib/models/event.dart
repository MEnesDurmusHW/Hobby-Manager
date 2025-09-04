class Event {
  final int? id;
  final String name;
  final DateTime dateTime;
  final String? location;
  final String? note;
  final int? mainHobbyId;
  final int? subHobbyId;
  final bool isCompleted;

  const Event({
    this.id,
    required this.name,
    required this.dateTime,
    this.location,
    this.note,
    this.mainHobbyId,
    this.subHobbyId,
    this.isCompleted = false,
  });

  // SQLite için Map'e dönüştürme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'name': name,
      'date_time': dateTime.millisecondsSinceEpoch,
      'location': location,
      'note': note,
      'main_hobby_id': mainHobbyId,
      'sub_hobby_id': subHobbyId,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  // Map'ten Event oluşturma
  factory Event.fromMap(Map<String, dynamic> map) {
    return Event(
      id: map['id']?.toInt(),
      name: map['name'] ?? '',
      dateTime: DateTime.fromMillisecondsSinceEpoch(map['date_time']),
      location: map['location'],
      note: map['note'],
      mainHobbyId: map['main_hobby_id']?.toInt(),
      subHobbyId: map['sub_hobby_id']?.toInt(),
      isCompleted: (map['is_completed'] ?? 0) == 1,
    );
  }

  // Kopya oluşturma (güncelleme için)
  Event copyWith({
    int? id,
    String? name,
    DateTime? dateTime,
    String? location,
    String? note,
    int? mainHobbyId,
    int? subHobbyId,
    bool? isCompleted,
  }) {
    return Event(
      id: id ?? this.id,
      name: name ?? this.name,
      dateTime: dateTime ?? this.dateTime,
      location: location ?? this.location,
      note: note ?? this.note,
      mainHobbyId: mainHobbyId ?? this.mainHobbyId,
      subHobbyId: subHobbyId ?? this.subHobbyId,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  String toString() {
    return 'Event(id: $id, name: $name, dateTime: $dateTime, location: $location, note: $note, mainHobbyId: $mainHobbyId, subHobbyId: $subHobbyId, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Event &&
      other.id == id &&
      other.name == name &&
      other.dateTime == dateTime &&
      other.location == location &&
      other.note == note &&
      other.mainHobbyId == mainHobbyId &&
      other.subHobbyId == subHobbyId &&
      other.isCompleted == isCompleted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      name.hashCode ^
      dateTime.hashCode ^
      location.hashCode ^
      note.hashCode ^
      mainHobbyId.hashCode ^
      subHobbyId.hashCode ^
      isCompleted.hashCode;
  }
}
