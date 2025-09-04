import 'package:flutter/cupertino.dart';
import 'package:hobby_manager/screens/add_edit_hobby_screen.dart';
import 'package:hobby_manager/services/navigation_service.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../providers/task_provider.dart';
import '../models/hobby_with_stack_score.dart';
import '../models/task.dart';
import '../widgets/section_header.dart';
import '../screens/add_edit_event_screen.dart';

class StackedTasksPreview extends StatelessWidget {
  const StackedTasksPreview({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<HobbyProvider, TaskProvider>(
      builder: (context, hobbyProvider, taskProvider, child) {
        return Container(
          margin: EdgeInsets.symmetric(horizontal: 16, vertical: 8),
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(16),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: SectionHeader(
                  icon: CupertinoIcons.layers,
                  title: 'Öncelik Sırası',
                  iconColor: CupertinoColors.systemOrange,
                  trailing: CupertinoButton(
                    padding: EdgeInsets.zero,
                    child: const Icon(CupertinoIcons.refresh, size: 20),
                    onPressed: () => hobbyProvider.updateStackedHobbies(),
                  ),
                ),
              ),
              if (hobbyProvider.stackedHobbies.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(32),
                  child: Center(
                    child: Column(
                      children: [
                        Icon(CupertinoIcons.layers, size: 48, color: CupertinoColors.systemGrey3),
                        Padding(
                          padding: const EdgeInsets.only(top: 12),
                          child: Text(
                            'Henüz hobi bulunmuyor',
                            style: TextStyle(fontSize: 16, color: CupertinoColors.systemGrey),
                          ),
                        ),
                      ],
                    ),
                  ),
                )
              else
                ListView.separated(
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  padding: const EdgeInsets.only(left: 16, right: 16, bottom: 16),
                  itemCount: hobbyProvider.stackedHobbies.length > 5
                      ? 5
                      : hobbyProvider.stackedHobbies.length,
                  separatorBuilder: (context, index) =>
                      const Padding(padding: EdgeInsets.only(top: 8)),
                  itemBuilder: (context, index) {
                    final hobbyWithScore = hobbyProvider.stackedHobbies[index];
                    return StackedHobbyItem(
                      hobbyWithScore: hobbyWithScore,
                      rank: index + 1,
                      onTap: () => _startHobbyTask(context, hobbyWithScore, taskProvider),
                    );
                  },
                ),
              if (hobbyProvider.stackedHobbies.length > 5)
                Padding(
                  padding: const EdgeInsets.only(bottom: 16),
                  child: Center(
                    child: Text(
                      '+${hobbyProvider.stackedHobbies.length - 5} daha',
                      style: const TextStyle(color: CupertinoColors.systemGrey, fontSize: 14),
                    ),
                  ),
                ),
            ],
          ),
        );
      },
    );
  }

  void _startHobbyTask(
    BuildContext context,
    HobbyWithStackScore hobbyWithScore,
    TaskProvider taskProvider,
  ) {
    showCupertinoModalPopup(
      context: context,
      builder: (context) => CupertinoActionSheet(
        title: Text(hobbyWithScore.hobby.name),
        message: Text('Bu hobi ile ne yapmak istiyorsunuz?'),
        actions: [
          CupertinoActionSheetAction(
            isDefaultAction: true,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(CupertinoIcons.play_fill, size: 18),
                const SizedBox(width: 8),
                Text('Şimdi Başla (${hobbyWithScore.hobby.duration} dk)'),
              ],
            ),
            onPressed: () async {
              Navigator.of(context).pop();
              _completeTaskNow(context, hobbyWithScore, taskProvider);
            },
          ),
          CupertinoActionSheetAction(
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.calendar_badge_plus, size: 18),
                SizedBox(width: 8),
                Text('Etkinlik Planla'),
              ],
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToCreateEvent(context, hobbyWithScore);
            },
          ),
          CupertinoActionSheetAction(
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(CupertinoIcons.pencil, size: 18),
                SizedBox(width: 8),
                Text('Hobi Düzenle'),
              ],
            ),
            onPressed: () {
              Navigator.of(context).pop();
              _navigateToEditHobby(context, hobbyWithScore);
            },
          ),
        ],
        cancelButton: CupertinoActionSheetAction(
          child: const Text('İptal'),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
    );
  }

  void _completeTaskNow(
    BuildContext context,
    HobbyWithStackScore hobbyWithScore,
    TaskProvider taskProvider,
  ) async {
    final task = Task(
      mainHobbyId: hobbyWithScore.hobby.id!,
      date: DateTime.now(),
      duration: hobbyWithScore.hobby.duration,
      isCompleted: true,
    );

    try {
      await taskProvider.addTask(task);
      if (context.mounted) {
        final hobbyProvider = Provider.of<HobbyProvider>(context, listen: false);
        await hobbyProvider.updateStackedHobbies();
        if (context.mounted) {
          _showSuccessDialog(context, hobbyWithScore.hobby.name);
        }
      }
    } catch (e) {
      if (context.mounted) {
        _showErrorDialog(context, 'Görev kaydedilirken hata oluştu');
      }
    }
  }

  void _navigateToCreateEvent(BuildContext context, HobbyWithStackScore hobbyWithScore) {
    NavigationService.showModalPopup(
      context: context,
      child: AddEditEventScreen(selectedHobby: hobbyWithScore.hobby),
    );
  }

  void _navigateToEditHobby(BuildContext context, HobbyWithStackScore hobbyWithScore) {
    NavigationService.showModalPopup(
      context: context,
      child: AddEditHobbyScreen(hobby: hobbyWithScore.hobby),
    );
  }

  void _showSuccessDialog(BuildContext context, String hobbyName) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Tebrikler! 🎉'),
        content: Text('$hobbyName hobisi tamamlandı!'),
        actions: [
          CupertinoDialogAction(
            child: const Text('Tamam'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }

  void _showErrorDialog(BuildContext context, String message) {
    showCupertinoDialog(
      context: context,
      builder: (context) => CupertinoAlertDialog(
        title: const Text('Hata'),
        content: Text(message),
        actions: [
          CupertinoDialogAction(
            child: const Text('Tamam'),
            onPressed: () => Navigator.of(context).pop(),
          ),
        ],
      ),
    );
  }
}

class StackedHobbyItem extends StatelessWidget {
  final HobbyWithStackScore hobbyWithScore;
  final int rank;
  final VoidCallback onTap;

  const StackedHobbyItem({
    super.key,
    required this.hobbyWithScore,
    required this.rank,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    final isTargetMet = hobbyWithScore.currentWeeklyCount >= hobbyWithScore.hobby.targetRepeat;

    return GestureDetector(
      onTap: isTargetMet ? null : onTap,
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: isTargetMet ? CupertinoColors.systemGreen.withOpacity(0.1) : CupertinoColors.white,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: isTargetMet
                ? CupertinoColors.systemGreen.withOpacity(0.3)
                : CupertinoColors.systemGrey4,
            width: 1,
          ),
        ),
        child: Row(
          children: [
            Padding(
              padding: const EdgeInsets.only(right: 12),
              child: Container(
                width: 32,
                height: 32,
                decoration: BoxDecoration(
                  color: isTargetMet ? CupertinoColors.systemGreen : _getRankColor(rank),
                  borderRadius: BorderRadius.circular(16),
                ),
                child: Center(
                  child: isTargetMet
                      ? const Icon(
                          CupertinoIcons.check_mark,
                          color: CupertinoColors.white,
                          size: 16,
                        )
                      : Text(
                          rank.toString(),
                          style: const TextStyle(
                            color: CupertinoColors.white,
                            fontSize: 14,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                ),
              ),
            ),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    hobbyWithScore.hobby.name,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: isTargetMet ? CupertinoColors.systemGreen : CupertinoColors.label,
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: 2),
                    child: Row(
                      children: [
                        Text(
                          '${hobbyWithScore.currentWeeklyCount}/${hobbyWithScore.hobby.targetRepeat}',
                          style: TextStyle(
                            fontSize: 13,
                            color: isTargetMet
                                ? CupertinoColors.systemGreen
                                : CupertinoColors.systemGrey,
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text('•', style: TextStyle(color: CupertinoColors.systemGrey2)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text(
                            '${hobbyWithScore.hobby.duration} dk',
                            style: TextStyle(fontSize: 13, color: CupertinoColors.systemGrey),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Text('•', style: TextStyle(color: CupertinoColors.systemGrey2)),
                        ),
                        Padding(
                          padding: const EdgeInsets.only(left: 8),
                          child: Container(
                            padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                            decoration: BoxDecoration(
                              color: _getEnergyColor(hobbyWithScore.hobby.energy).withOpacity(0.1),
                              borderRadius: BorderRadius.circular(6),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  _getEnergyIcon(hobbyWithScore.hobby.energy),
                                  size: 10,
                                  color: _getEnergyColor(hobbyWithScore.hobby.energy),
                                ),
                                Padding(
                                  padding: const EdgeInsets.only(left: 2),
                                  child: Text(
                                    _getEnergyText(hobbyWithScore.hobby.energy),
                                    style: TextStyle(
                                      fontSize: 10,
                                      fontWeight: FontWeight.w500,
                                      color: _getEnergyColor(hobbyWithScore.hobby.energy),
                                    ),
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Text(
                  hobbyWithScore.stackScore.toStringAsFixed(1),
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: isTargetMet ? CupertinoColors.systemGreen : CupertinoColors.systemBlue,
                  ),
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 2),
                  child: Text(
                    'puan',
                    style: TextStyle(fontSize: 12, color: CupertinoColors.systemGrey2),
                  ),
                ),
              ],
            ),
            if (!isTargetMet) ...[
              Padding(
                padding: const EdgeInsets.only(left: 8),
                child: Icon(
                  CupertinoIcons.chevron_right,
                  size: 16,
                  color: CupertinoColors.systemGrey2,
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }

  Color _getRankColor(int rank) {
    switch (rank) {
      case 1:
        return CupertinoColors.systemOrange;
      case 2:
        return CupertinoColors.systemBlue;
      case 3:
        return CupertinoColors.systemPurple;
      default:
        return CupertinoColors.systemGrey;
    }
  }

  Color _getEnergyColor(int energy) {
    switch (energy) {
      case 1:
        return CupertinoColors.systemGreen;
      case 2:
        return CupertinoColors.systemOrange;
      case 3:
        return CupertinoColors.systemRed;
      default:
        return CupertinoColors.systemGreen;
    }
  }

  IconData _getEnergyIcon(int energy) {
    switch (energy) {
      case 1:
        return CupertinoIcons.circle;
      case 2:
        return CupertinoIcons.circle_fill;
      case 3:
        return CupertinoIcons.scope;
      default:
        return CupertinoIcons.circle;
    }
  }

  String _getEnergyText(int energy) {
    switch (energy) {
      case 1:
        return 'Rahatım';
      case 2:
        return 'Dikkat';
      case 3:
        return 'Tam Odak';
      default:
        return 'Rahatım';
    }
  }
}
