import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../providers/task_provider.dart';
import '../services/stack_service.dart';
import '../widgets/section_header.dart';
import '../widgets/stack_item_widget.dart';

class HobbyStatistics extends StatelessWidget {
  final DateTime startOfWeek;

  const HobbyStatistics({super.key, required this.startOfWeek});

  @override
  Widget build(BuildContext context) {
    return Consumer2<HobbyProvider, TaskProvider>(
      builder: (context, hobbyProvider, taskProvider, child) {
        return Container(
          decoration: BoxDecoration(
            color: CupertinoColors.systemGrey6,
            borderRadius: BorderRadius.circular(16),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                icon: CupertinoIcons.chart_pie_fill,
                title: 'Stack Puanları',
                iconColor: CupertinoColors.systemPurple,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 16),
                child: hobbyProvider.hobbies.isEmpty
                  ? const Center(
                      child: Padding(
                        padding: EdgeInsets.all(32),
                        child: Text(
                          'İstatistik göstermek için hobi ekleyin',
                          style: TextStyle(
                            fontSize: 16,
                            color: CupertinoColors.systemGrey,
                          ),
                        ),
                      ),
                    )
                  : FutureBuilder(
                  future: _generateStackStatistics(hobbyProvider, taskProvider),
                  builder: (context, snapshot) {
                    if (snapshot.connectionState == ConnectionState.waiting) {
                      return const Center(
                        child: CupertinoActivityIndicator(),
                      );
                    }

                    final stackedHobbies = snapshot.data!;
                    
                      return Container(
                        decoration: BoxDecoration(
                          color: CupertinoColors.white,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: CupertinoColors.systemGrey4,
                            width: 1,
                          ),
                        ),
                        child: Column(
                          children: [
                            const Padding(
                              padding: EdgeInsets.all(16),
                              child: Row(
                                children: [
                                  Text(
                                    'Hobi',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: CupertinoColors.systemGrey,
                                    ),
                                  ),
                                  Spacer(),
                                  Text(
                                    'Stack Puanı',
                                    style: TextStyle(
                                      fontSize: 14,
                                      fontWeight: FontWeight.w600,
                                      color: CupertinoColors.systemGrey,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            ListView.separated(
                              shrinkWrap: true,
                              physics: const NeverScrollableScrollPhysics(),
                              itemCount: stackedHobbies.length,
                              separatorBuilder: (context, index) => Container(
                                height: 1,
                                color: CupertinoColors.systemGrey5,
                              ),
                              itemBuilder: (context, index) {
                                final hobbyWithScore = stackedHobbies[index];
                                return StackItemWidget(
                                  hobbyWithScore: hobbyWithScore,
                                  rank: index + 1,
                                );
                              },
                            ),
                          ],
                        ),
                      );
                    },
                  ),
                ),
            ],
          ),
        );
      },
    );
  }


  Future<List<dynamic>> _generateStackStatistics(
    HobbyProvider hobbyProvider,
    TaskProvider taskProvider,
  ) async {
    final stackService = StackService();
    return await stackService.getStackedHobbies(hobbyProvider.hobbies, startOfWeek);
  }
}
