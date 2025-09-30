import 'package:anothertry/add_task_page.dart';
import 'package:anothertry/pages/reports_page.dart';
import 'package:anothertry/Widgtes/SmartFocusCard.dart';
import 'package:anothertry/Widgtes/ToDoListState.dart'; // This now also provides Todo class
import 'package:anothertry/pages/task_statistics_page.dart';
import 'package:anothertry/theme.dart';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Import for DateFormat
import 'package:syncfusion_flutter_charts/charts.dart'; // Import for charts

class ChartData {
  ChartData(this.x, this.y, this.color);
  final String x;
  final double y;
  final Color color;
}

class FocusDashboardPage extends StatelessWidget {
  const FocusDashboardPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.grey[100],
      body: CustomScrollView(
        slivers: [
          SliverAppBar(
            backgroundColor: const Color(0xFF2CB1BC),
            floating: true,
            pinned: true,
            elevation: 0,
            leading: IconButton(
              icon: const Icon(Icons.arrow_back_ios, color: Colors.black),
              onPressed: () => Navigator.of(context).pop(),
            ),
            title: Text(
              'Focus Dashboard',
              style: GoogleFonts.inter(
                color: Colors.black,
                fontWeight: FontWeight.bold,
              ),
            ),
            actions: [
              IconButton(
                icon: const Icon(Icons.bar_chart),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const ReportsPage(),
                    ),
                  );
                },
              ),
              IconButton(
                icon: const Icon(Icons.add),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const AddTaskPage(),
                    ),
                  );
                },
              ),
              // Removed IconButton for ThemeProvider as it's not found
            ],
          ),
          SliverToBoxAdapter(
            child: Padding(
              padding: const EdgeInsets.all(AppTheme.baseline),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildProgressTracker(context),
                  const SizedBox(height: AppTheme.gutter),
                  const SmartFocusCard(),
                  const SizedBox(height: AppTheme.gutter),
                  _buildStatisticsCard(),
                  const SizedBox(height: AppTheme.gutter), // Add spacing
                  _buildMonthlyCompletedTasksChart(context), // Add the new chart
                  const SizedBox(height: AppTheme.gutter),
                  _buildFocusTimeSummary(context),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMonthlyCompletedTasksChart(BuildContext context) {
    final toDoListState = Provider.of<ToDoListState>(context);
    final now = DateTime.now();
    final startOfMonth = DateTime(now.year, now.month, 1);
    final endOfMonth = DateTime(now.year, now.month + 1, 0); // Last day of the current month

    final completedTasksThisMonth = toDoListState.todos.where((todo) {
      return todo.isDone &&
             todo.dueDate != null &&
             todo.dueDate!.isAfter(startOfMonth.subtract(const Duration(days: 1))) && // Tasks from start of month
             todo.dueDate!.isBefore(endOfMonth.add(const Duration(days: 1))); // Tasks until end of month
    }).toList();

    final Map<String, Map<String, int>> monthlyPriorityCounts = {};

    for (final task in completedTasksThisMonth) {
      final dateKey = DateFormat('yyyy-MM-dd').format(task.dueDate!);
      monthlyPriorityCounts.putIfAbsent(dateKey, () => {});
      monthlyPriorityCounts[dateKey]!.update(
        task.priority,
        (value) => value + 1,
        ifAbsent: () => 1,
      );
    }

    final List<String> priorities = ['Low', 'Medium', 'High', 'Critical'];
    final List<Color> priorityColors = [
      Colors.green, // Low
      Colors.orange, // Medium
      Colors.red, // High
      Colors.purple, // Critical
    ];

    final List<StackedColumnSeries<ChartData, String>> series = [];

    for (int i = 0; i < priorities.length; i++) {
      final priority = priorities[i];
      final color = priorityColors[i];

      final List<ChartData> data = [];
      for (final dateKey in monthlyPriorityCounts.keys.toList()..sort()) {
        data.add(ChartData(
          dateKey,
          (monthlyPriorityCounts[dateKey]![priority] ?? 0).toDouble(),
          color,
        ));
      }

      series.add(
        StackedColumnSeries<ChartData, String>(
          dataSource: data,
          xValueMapper: (ChartData data, _) => data.x,
          yValueMapper: (ChartData data, _) => data.y,
          name: priority,
          color: color,
          dataLabelSettings: const DataLabelSettings(isVisible: true),
        ),
      );
    }

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.baseline),
        child: SizedBox(
          height: 300, // Adjust height as needed
          child: SfCartesianChart(
            primaryXAxis: CategoryAxis(
              title: AxisTitle(text: 'Date'),
              labelRotation: -45, // Rotate labels for better readability
            ),
            primaryYAxis: NumericAxis(
              title: AxisTitle(text: 'Number of Tasks'),
              minimum: 0,
            ),
            series: series,
            legend: Legend(isVisible: true),
            tooltipBehavior: TooltipBehavior(enable: true),
            title: ChartTitle(text: 'Monthly Completed Tasks by Priority'),
          ),
        ),
      ),
    );
  }

  Widget _buildStatisticsCard() {
    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: const Padding(
        padding: EdgeInsets.all(AppTheme.baseline),
        child: SizedBox(
          height: 400,
          child: TaskStatisticsPage(),
        ),
      ),
    );
  }

  Widget _buildProgressTracker(BuildContext context) {
    final toDoListState = Provider.of<ToDoListState>(context);
    final today = DateTime.now();
    final todaysTasks = toDoListState.todos.where((todo) {
      return todo.dueDate != null &&
          todo.dueDate!.year == today.year &&
          todo.dueDate!.month == today.month &&
          todo.dueDate!.day == today.day;
    }).toList();
    final completedTasks = todaysTasks.where((todo) => todo.isDone).toList();
    final progress =
        todaysTasks.isNotEmpty ? completedTasks.length / todaysTasks.length : 0.0;

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.baseline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Today\'s Progress',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.gutter),
            LinearProgressIndicator(
              value: progress,
              minHeight: 10,
              backgroundColor: Colors.grey[300],
              valueColor:
                  const AlwaysStoppedAnimation<Color>(AppTheme.primaryColor),
            ),
            const SizedBox(height: AppTheme.baseline),
            Text(
              '${(progress * 100).toStringAsFixed(0)}% of tasks completed today',
              style: GoogleFonts.inter(fontSize: 16),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFocusTimeSummary(BuildContext context) {
    // Removed UserProfileState as it's not found
    final toDoListState = Provider.of<ToDoListState>(context);
    final Map<String, int> focusTimeData = {}; // Placeholder for focusTimeData

    int totalFocusMinutes = focusTimeData.values.fold(0, (sum, minutes) => sum + minutes);

    return Card(
      elevation: 2,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(16),
      ),
      child: Padding(
        padding: const EdgeInsets.all(AppTheme.baseline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              'Focus Time Summary',
              style: GoogleFonts.inter(
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: AppTheme.gutter),
            Text(
              'Total Focus Time: ${totalFocusMinutes} minutes',
              style: GoogleFonts.inter(fontSize: 16, fontWeight: FontWeight.w500),
            ),
            const SizedBox(height: AppTheme.baseline),
            if (focusTimeData.isEmpty)
              Text(
                'No focus time recorded yet.',
                style: GoogleFonts.inter(fontSize: 14, color: Colors.grey[600]),
              )
            else
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: focusTimeData.entries.map((entry) {
                  final taskId = entry.key;
                  final minutes = entry.value;
                  final task = toDoListState.todos.firstWhere(
                    (t) => t.id == taskId,
                    orElse: () => Todo(title: 'Unknown Task', id: taskId), // Provide a fallback
                  );
                  return Padding(
                    padding: const EdgeInsets.symmetric(vertical: AppTheme.baseline / 4),
                    child: Text(
                      '${task.title}: ${minutes} minutes',
                      style: GoogleFonts.inter(fontSize: 14),
                    ),
                  );
                }).toList(),
              ),
          ],
        ),
      ),
    );
  }
}
