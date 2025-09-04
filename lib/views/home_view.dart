import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../providers/hobby_provider.dart';
import '../providers/event_provider.dart';
import '../providers/task_provider.dart';
import '../subviews/home_summary.dart';
import '../subviews/stacked_tasks_preview.dart';
import '../subviews/calendar_preview.dart';

class HomeView extends StatelessWidget {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: const CupertinoNavigationBar(
        middle: Text('Hobby Manager'),
        backgroundColor: CupertinoColors.systemBackground,
        border: Border(bottom: BorderSide(color: CupertinoColors.separator, width: 0.5)),
      ),
      child: SafeArea(
        child: Consumer3<HobbyProvider, EventProvider, TaskProvider>(
          builder: (context, hobbyProvider, eventProvider, taskProvider, child) {
            if (hobbyProvider.isLoading || eventProvider.isLoading || taskProvider.isLoading) {
              return const Center(child: CupertinoActivityIndicator(radius: 20));
            }

            return CupertinoScrollbar(
              child: CustomScrollView(
                physics: const BouncingScrollPhysics(parent: AlwaysScrollableScrollPhysics()),
                slivers: [
                  const HomeSummary(),
                  const StackedTasksPreview(),
                  const CalendarPreview(),
                ].map((e) => SliverToBoxAdapter(child: e)).toList(),
              ),
            );
          },
        ),
      ),
    );
  }
}
