import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:anothertry/Widgtes/ToDoListState.dart';
import 'package:anothertry/theme.dart';
import 'package:anothertry/add_task_page.dart';
import 'package:anothertry/page_transition.dart';

class DueTasksCard extends StatelessWidget {
  const DueTasksCard({super.key});

  @override
  Widget build(BuildContext context) {
    return Consumer<ToDoListState>(
      builder: (context, toDoListState, child) {
        final dueTasks = toDoListState.todos.where((todo) => !todo.isDone && todo.dueDate != null && todo.dueDate!.isAfter(DateTime.now().subtract(const Duration(days: 1)))).toList();
        final upcomingTasks = dueTasks.where((todo) => todo.dueDate!.isAfter(DateTime.now())).toList();
        final overdueTasks = dueTasks.where((todo) => todo.dueDate!.isBefore(DateTime.now().subtract(const Duration(days: 1)))).toList();

        return Column(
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
                  'Due Tasks',
                  style: Theme.of(context).textTheme.headlineSmall!.copyWith(fontWeight: FontWeight.bold), // Use headlineSmall for better hierarchy
                ),
              ],
            ),
            const SizedBox(height: AppTheme.gutter),
            if (upcomingTasks.isEmpty && overdueTasks.isEmpty)
              Text(
                'No tasks due soon!',
                style: Theme.of(context).textTheme.bodyLarge,
              ),
            if (overdueTasks.isNotEmpty) ...[
              Text(
                'Overdue (${overdueTasks.length})',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppTheme.criticalColor),
              ),
              ...overdueTasks.map((todo) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTheme.baseline / 4), // Add vertical padding
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline), // Consistent horizontal padding
                  leading: Icon(Icons.warning, color: AppTheme.criticalColor),
                  title: Text(todo.title, style: Theme.of(context).textTheme.titleMedium), // Use titleMedium for task titles
                  subtitle: Text('Due: ${todo.dueDate!.toLocal().toString().split(' ')[0]}', style: Theme.of(context).textTheme.bodySmall), // Use bodySmall for subtitle
                  onTap: () {
                    Navigator.push(
                      context,
                      CustomPageTransition(
                        child: AddTaskPage(initialTask: todo),
                      ),
                    );
                  },
                ),
              )).toList(),
              const SizedBox(height: AppTheme.baseline),
            ],
            if (upcomingTasks.isNotEmpty) ...[
              Text(
                'Upcoming (${upcomingTasks.length})',
                style: Theme.of(context).textTheme.titleMedium!.copyWith(color: AppTheme.mediumColor),
              ),
              ...upcomingTasks.map((todo) => Padding(
                padding: const EdgeInsets.symmetric(vertical: AppTheme.baseline / 4), // Add vertical padding
                child: ListTile(
                  contentPadding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline), // Consistent horizontal padding
                  leading: Icon(Icons.event, color: AppTheme.mediumColor),
                  title: Text(todo.title, style: Theme.of(context).textTheme.titleMedium), // Use titleMedium for task titles
                  subtitle: Text('Due: ${todo.dueDate!.toLocal().toString().split(' ')[0]}', style: Theme.of(context).textTheme.bodySmall), // Use bodySmall for subtitle
                  onTap: () {
                    Navigator.push(
                      context,
                      CustomPageTransition(
                        child: AddTaskPage(initialTask: todo),
                      ),
                    );
                  },
                ),
              )).toList(),
            ],
          ],
        );
      },
    );
  }
}
