class SubHobby {
  final int? id;
  final int mainHobbyId;
  final String name;

  const SubHobby({
    this.id,
    required this.mainHobbyId,
    required this.name,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'main_hobby_id': mainHobbyId,
      'name': name,
    };
  }

  factory SubHobby.fromMap(Map<String, dynamic> map) {
    return SubHobby(
      id: map['id']?.toInt(),
      mainHobbyId: map['main_hobby_id']?.toInt() ?? 0,
      name: map['name'] ?? '',
    );
  }

  SubHobby copyWith({
    int? id,
    int? mainHobbyId,
    String? name,
  }) {
    return SubHobby(
      id: id ?? this.id,
      mainHobbyId: mainHobbyId ?? this.mainHobbyId,
      name: name ?? this.name,
    );
  }

  @override
  String toString() {
    return 'SubHobby(id: $id, mainHobbyId: $mainHobbyId, name: $name)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is SubHobby &&
      other.id == id &&
      other.mainHobbyId == mainHobbyId &&
      other.name == name;
  }

  @override
  int get hashCode {
    return id.hashCode ^
      mainHobbyId.hashCode ^
      name.hashCode;
  }
}
