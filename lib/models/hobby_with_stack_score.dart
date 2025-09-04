import 'main_hobby.dart';

class HobbyWithStackScore {
  final MainHobby hobby;
  final double stackScore;
  final int currentWeeklyCount;

  const HobbyWithStackScore({
    required this.hobby,
    required this.stackScore,
    required this.currentWeeklyCount,
  });

  @override
  String toString() {
    return 'HobbyWithStackScore(hobby: ${hobby.name}, stackScore: $stackScore, currentWeeklyCount: $currentWeeklyCount)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    
    return other is HobbyWithStackScore &&
      other.hobby == hobby &&
      other.stackScore == stackScore &&
      other.currentWeeklyCount == currentWeeklyCount;
  }

  @override
  int get hashCode {
    return hobby.hashCode ^
      stackScore.hashCode ^
      currentWeeklyCount.hashCode;
  }
}
