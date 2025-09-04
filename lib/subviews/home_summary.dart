import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../providers/task_provider.dart';
import '../services/stack_service.dart';
import '../models/hobby_with_stack_score.dart';
import '../widgets/section_header.dart';
import '../widgets/recommendation_card.dart';
import '../widgets/stats_row_widget.dart';

class HomeSummary extends StatelessWidget {
  const HomeSummary({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer2<HobbyProvider, TaskProvider>(
      builder: (context, hobbyProvider, taskProvider, child) {
        final stackService = StackService();
        final startOfWeek = stackService.getStartOfWeek(DateTime.now());

        return Container(
          margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
          decoration: BoxDecoration(
            color: CupertinoColors.systemBlue.withOpacity(0.1),
            borderRadius: BorderRadius.circular(16),
            border: Border.all(
              color: CupertinoColors.systemBlue.withOpacity(0.3),
              width: 1,
            ),
          ),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SectionHeader(
                icon: CupertinoIcons.chart_pie,
                title: 'Bu Hafta Özet',
                iconColor: CupertinoColors.systemBlue,
              ),
              Padding(
                padding: const EdgeInsets.only(top: 12),
                child: FutureBuilder<HobbyWithStackScore?>(
                  future: hobbyProvider.getRecommendedHobby(),
                  builder: (context, snapshot) {
                    final recommendedHobby = snapshot.data;
                    
                    return Column(
                      children: [
                        if (recommendedHobby != null) ...[
                          RecommendationCard(hobbyWithScore: recommendedHobby),
                          Padding(
                            padding: const EdgeInsets.only(top: 12),
                            child: StatsRowWidget(
                              hobbyProvider: hobbyProvider,
                              taskProvider: taskProvider,
                              startOfWeek: startOfWeek,
                            ),
                          ),
                        ] else
                          StatsRowWidget(
                            hobbyProvider: hobbyProvider,
                            taskProvider: taskProvider,
                            startOfWeek: startOfWeek,
                          ),
                      ],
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

}