import 'package:anothertry/focus_dashboard_page.dart';
import 'package:anothertry/pages/reports_page.dart';
import 'package:anothertry/pages/task_statistics_page.dart';
import 'package:anothertry/focus_dashboard_page.dart';
import 'package:anothertry/pages/reports_page.dart';
import 'package:anothertry/pages/task_statistics_page.dart';
import 'package:flutter/material.dart';
import '../../theme.dart';
import 'package:anothertry/page_transition.dart'; // Import CustomPageTransition

class SmartFocusCard extends StatelessWidget {
  const SmartFocusCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Card(
      // Card styling now inherited from AppTheme.lightTheme.cardTheme
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.baseline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 4,
                  height: 24,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(width: 8),
                Text(
                  'Smart Focus',
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.gutter),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline), // Consistent horizontal padding
              leading: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.primary),
              title: Text('Timetable', style: Theme.of(context).textTheme.titleMedium),
              onTap: () {
                Navigator.push(
                  context,
                  CustomPageTransition(
                    child: const FocusDashboardPage(),
                  ),
                );
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline), // Consistent horizontal padding
              leading: Icon(Icons.track_changes, color: Theme.of(context).colorScheme.secondary),
              title: Text('Goal Tracking', style: Theme.of(context).textTheme.titleMedium),
              onTap: () {
                Navigator.push(
                  context,
                  CustomPageTransition(
                    child: const ReportsPage(),
                  ),
                );
              },
            ),
            ListTile(
              contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline), // Consistent horizontal padding
              leading: Icon(Icons.check_circle_outline, color: AppTheme.lowColor),
              title: Text('Tasks Completed', style: Theme.of(context).textTheme.titleMedium),
              onTap: () {
                Navigator.push(
                  context,
                  CustomPageTransition(
                    child: const TaskStatisticsPage(),
                  ),
                );
              },
            ),
          ],
        ),
      ),
    );
  }
}
