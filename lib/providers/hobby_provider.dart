import 'package:flutter/foundation.dart';
import '../models/main_hobby.dart';
import '../models/sub_hobby.dart';
import '../models/hobby_with_stack_score.dart';
import '../repositories/hobby_repository.dart';
import '../repositories/sub_hobby_repository.dart';
import '../services/stack_service.dart';

class HobbyProvider extends ChangeNotifier {
  final HobbyRepository _hobbyRepository = HobbyRepository();
  final SubHobbyRepository _subHobbyRepository = SubHobbyRepository();
  final StackService _stackService = StackService();
  
  List<MainHobby> _hobbies = [];
  List<SubHobby> _subHobbies = [];
  List<HobbyWithStackScore> _stackedHobbies = [];
  bool _isLoading = false;

  List<MainHobby> get hobbies => _hobbies;
  List<SubHobby> get subHobbies => _subHobbies;
  List<HobbyWithStackScore> get stackedHobbies => _stackedHobbies;
  bool get isLoading => _isLoading;

  Future<void> loadHobbies() async {
    _isLoading = true;
    notifyListeners();
    
    try {
      _hobbies = await _hobbyRepository.getAll();
      await updateStackedHobbies();
    } catch (e) {
      debugPrint('Error loading hobbies: $e');
    }
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> updateStackedHobbies([DateTime? date]) async {
    if (_hobbies.isEmpty) return;
    
    final startOfWeek = _stackService.getStartOfWeek(date ?? DateTime.now());
    _stackedHobbies = await _stackService.getStackedHobbies(_hobbies, startOfWeek);
    notifyListeners();
  }

  Future<void> addHobby(MainHobby hobby) async {
    try {
      // Max 5 ana hobi kontrolü
      if (!await _hobbyRepository.canAddMainHobby()) {
        throw Exception('Maksimum 5 ana hobi oluşturabilirsiniz');
      }
      
      final id = await _hobbyRepository.insert(hobby);
      final newHobby = hobby.copyWith(id: id);
      _hobbies.add(newHobby);
      await updateStackedHobbies();
    } catch (e) {
      debugPrint('Error adding hobby: $e');
      rethrow;
    }
  }

  Future<void> updateHobby(MainHobby hobby) async {
    try {
      await _hobbyRepository.update(hobby);
      final index = _hobbies.indexWhere((h) => h.id == hobby.id);
      if (index != -1) {
        _hobbies[index] = hobby;
        await updateStackedHobbies();
      }
    } catch (e) {
      debugPrint('Error updating hobby: $e');
      rethrow;
    }
  }

  Future<void> deleteHobby(int id) async {
    try {
      await _hobbyRepository.delete(id);
      _hobbies.removeWhere((hobby) => hobby.id == id);
      await updateStackedHobbies();
    } catch (e) {
      debugPrint('Error deleting hobby: $e');
      rethrow;
    }
  }

  Future<HobbyWithStackScore?> getRecommendedHobby({
    int? currentEnergy,
    String? currentLocation,
  }) async {
    return await _stackService.getRecommendedHobby(
      hobbies: _hobbies,
      currentEnergy: currentEnergy,
      currentLocation: currentLocation,
    );
  }

  List<HobbyWithStackScore> getHobbiesByEnergyAndLocation({
    int? currentEnergy,
    String? currentLocation,
  }) {
    return _stackService.filterByEnergyAndLocation(
      hobbies: _stackedHobbies,
      currentEnergy: currentEnergy,
      currentLocation: currentLocation,
    );
  }

  MainHobby? getHobbyById(int id) {
    try {
      return _hobbies.firstWhere((hobby) => hobby.id == id);
    } catch (e) {
      return null;
    }
  }

  bool get canAddMainHobby => _hobbies.length < 5;

  // Sub Hobby Methods
  Future<void> loadSubHobbies(int mainHobbyId) async {
    try {
      _subHobbies = await _subHobbyRepository.getSubHobbiesByMainHobbyId(mainHobbyId);
      notifyListeners();
    } catch (e) {
      debugPrint('Error loading sub hobbies: $e');
    }
  }

  Future<void> addSubHobby(SubHobby subHobby) async {
    try {
      final id = await _subHobbyRepository.insertSubHobby(subHobby);
      final newSubHobby = subHobby.copyWith(id: id);
      _subHobbies.add(newSubHobby);
      notifyListeners();
    } catch (e) {
      debugPrint('Error adding sub hobby: $e');
      rethrow;
    }
  }

  Future<void> updateSubHobby(SubHobby subHobby) async {
    try {
      await _subHobbyRepository.updateSubHobby(subHobby);
      final index = _subHobbies.indexWhere((sh) => sh.id == subHobby.id);
      if (index != -1) {
        _subHobbies[index] = subHobby;
        notifyListeners();
      }
    } catch (e) {
      debugPrint('Error updating sub hobby: $e');
      rethrow;
    }
  }

  Future<void> deleteSubHobby(int id) async {
    try {
      await _subHobbyRepository.deleteSubHobby(id);
      _subHobbies.removeWhere((subHobby) => subHobby.id == id);
      notifyListeners();
    } catch (e) {
      debugPrint('Error deleting sub hobby: $e');
      rethrow;
    }
  }
}
