class Task {
  final int? id;
  final int mainHobbyId;
  final int? subHobbyId;
  final DateTime date;
  final int duration; // dakika
  final bool isCompleted;

  const Task({
    this.id,
    required this.mainHobbyId,
    this.subHobbyId,
    required this.date,
    required this.duration,
    this.isCompleted = false,
  });

  // SQLite için Map'e dönüştürme
  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'main_hobby_id': mainHobbyId,
      'sub_hobby_id': subHobbyId,
      'date': date.millisecondsSinceEpoch,
      'duration': duration,
      'is_completed': isCompleted ? 1 : 0,
    };
  }

  // Map'ten Task oluşturma
  factory Task.fromMap(Map<String, dynamic> map) {
    return Task(
      id: map['id']?.toInt(),
      mainHobbyId: map['main_hobby_id']?.toInt() ?? 0,
      subHobbyId: map['sub_hobby_id']?.toInt(),
      date: DateTime.fromMillisecondsSinceEpoch(map['date']),
      duration: map['duration']?.toInt() ?? 0,
      isCompleted: map['is_completed'] == 1,
    );
  }

  // Kopya oluşturma (güncelleme için)
  Task copyWith({
    int? id,
    int? mainHobbyId,
    int? subHobbyId,
    DateTime? date,
    int? duration,
    bool? isCompleted,
  }) {
    return Task(
      id: id ?? this.id,
      mainHobbyId: mainHobbyId ?? this.mainHobbyId,
      subHobbyId: subHobbyId ?? this.subHobbyId,
      date: date ?? this.date,
      duration: duration ?? this.duration,
      isCompleted: isCompleted ?? this.isCompleted,
    );
  }

  @override
  String toString() {
    return 'Task(id: $id, mainHobbyId: $mainHobbyId, subHobbyId: $subHobbyId, date: $date, duration: $duration, isCompleted: $isCompleted)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is Task &&
      other.id == id &&
      other.mainHobbyId == mainHobbyId &&
      other.subHobbyId == subHobbyId &&
      other.date == date &&
      other.duration == duration &&
      other.isCompleted == isCompleted;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      mainHobbyId.hashCode ^
      subHobbyId.hashCode ^
      date.hashCode ^
      duration.hashCode ^
      isCompleted.hashCode;
  }
}
