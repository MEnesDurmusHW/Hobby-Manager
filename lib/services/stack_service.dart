import '../models/main_hobby.dart';
import '../models/hobby_with_stack_score.dart';
import '../repositories/task_repository.dart';
import '../repositories/event_repository.dart';

class StackService {
  final TaskRepository _taskRepository = TaskRepository();
  final EventRepository _eventRepository = EventRepository();

  /// PRD'ye göre stack puanı hesaplama
  /// İlk tekrar için puan = önem değeri
  /// Tekrar önemi (TÖ) düşüş kuralı:
  /// TÖ=3 → her tekrar 0.5 puan düşer
  /// TÖ=2 → her tekrar 1 puan düşer  
  /// TÖ=1 → her tekrar 1.5 puan düşer
  /// Minimum puan: 1 (daha aşağı düşmez)
  Future<double> calculateStackScore(MainHobby hobby, DateTime startOfWeek) async {
    final weeklyTaskCount = await _taskRepository.getWeeklyTaskCount(hobby.id!, startOfWeek);
    
    // İlk tekrar için puan = önem değeri
    double score = hobby.importance.toDouble();
    
    // Tekrar sayısına göre puanı düşür
    double decreasePerRepeat;
    switch (hobby.repeatImportance) {
      case 3:
        decreasePerRepeat = 0.5;
        break;
      case 2:
        decreasePerRepeat = 1.0;
        break;
      case 1:
        decreasePerRepeat = 1.5;
        break;
      default:
        decreasePerRepeat = 1.0;
    }
    
    // Her tekrar için puanı düşür
    score -= (weeklyTaskCount * decreasePerRepeat);
    
    // Minimum puan 1
    return score < 1.0 ? 1.0 : score;
  }

  /// Haftalık hedef tekrarına ulaşıp ulaşmadığını kontrol et
  Future<bool> isWeeklyTargetMet(MainHobby hobby, DateTime startOfWeek) async {
    final weeklyTaskCount = await _taskRepository.getWeeklyTaskCount(hobby.id!, startOfWeek);
    return weeklyTaskCount >= hobby.targetRepeat;
  }

  /// Hobi için bu hafta planlı event olup olmadığını kontrol et
  Future<bool> hasPlannedEventThisWeek(MainHobby hobby, DateTime startOfWeek) async {
    final endOfWeek = startOfWeek.add(const Duration(days: 7));
    final events = await _eventRepository.getEventsForHobby(hobby.id!, startOfWeek, endOfWeek);
    
    // Tamamlanmamış eventler var mı kontrol et
    return events.any((event) => !event.isCompleted);
  }

  /// Tüm hobileri stack puanlarına göre sırala
  Future<List<HobbyWithStackScore>> getStackedHobbies(List<MainHobby> hobbies, DateTime startOfWeek) async {
    List<HobbyWithStackScore> hobbiesWithScores = [];
    
    for (MainHobby hobby in hobbies) {
      final stackScore = await calculateStackScore(hobby, startOfWeek);
      final weeklyCount = await _taskRepository.getWeeklyTaskCount(hobby.id!, startOfWeek);
      
      hobbiesWithScores.add(HobbyWithStackScore(
        hobby: hobby,
        stackScore: stackScore,
        currentWeeklyCount: weeklyCount,
      ));
    }
    
    // Stack puanına göre azalan sırada sırala (en yüksek puan en üstte)
    hobbiesWithScores.sort((a, b) => b.stackScore.compareTo(a.stackScore));
    
    return hobbiesWithScores;
  }

  /// Haftalık hedefi tamamlanmış ve planlı eventi olan hobileri filtrele
  Future<List<HobbyWithStackScore>> getActiveHobbies(List<MainHobby> hobbies, DateTime startOfWeek) async {
    List<HobbyWithStackScore> allHobbies = await getStackedHobbies(hobbies, startOfWeek);
    List<HobbyWithStackScore> activeHobbies = [];
    
    for (HobbyWithStackScore hobbyWithScore in allHobbies) {
      // Haftalık hedefi tamamlanmış mı kontrol et
      bool targetMet = hobbyWithScore.currentWeeklyCount >= hobbyWithScore.hobby.targetRepeat;
      
      // Planlı event var mı kontrol et
      bool hasPlannedEvent = await hasPlannedEventThisWeek(hobbyWithScore.hobby, startOfWeek);
      
      // Hedef tamamlanmamış VE planlı event yoksa stack'e dahil et
      if (!targetMet && !hasPlannedEvent) {
        activeHobbies.add(hobbyWithScore);
      }
    }
    
    return activeHobbies;
  }

  /// Mevcut enerjiye ve mekana göre uygun hobileri filtrele
  List<HobbyWithStackScore> filterByEnergyAndLocation({
    required List<HobbyWithStackScore> hobbies,
    int? currentEnergy,
    String? currentLocation,
  }) {
    return hobbies.where((hobbyWithScore) {
      bool energyMatch = currentEnergy == null || hobbyWithScore.hobby.energy <= currentEnergy;
      bool locationMatch = currentLocation == null || 
                          hobbyWithScore.hobby.location == null ||
                          hobbyWithScore.hobby.location == currentLocation ||
                          hobbyWithScore.hobby.location == 'Her yer';
      
      return energyMatch && locationMatch;
    }).toList();
  }

  /// Haftanın başlangıcını hesapla (Pazartesi)
  DateTime getStartOfWeek(DateTime date) {
    int weekday = date.weekday;
    return DateTime(date.year, date.month, date.day).subtract(Duration(days: weekday - 1));
  }

  /// Önerilebilir hobi bul (en yüksek stack puanlı ve uygun koşullardaki)
  Future<HobbyWithStackScore?> getRecommendedHobby({
    required List<MainHobby> hobbies,
    int? currentEnergy,
    String? currentLocation,
    DateTime? date,
  }) async {
    final startOfWeek = getStartOfWeek(date ?? DateTime.now());
    final activeHobbies = await getActiveHobbies(hobbies, startOfWeek);
    
    if (activeHobbies.isEmpty) return null;
    
    final filteredHobbies = filterByEnergyAndLocation(
      hobbies: activeHobbies,
      currentEnergy: currentEnergy,
      currentLocation: currentLocation,
    );
    
    return filteredHobbies.isNotEmpty ? filteredHobbies.first : null;
  }
}
