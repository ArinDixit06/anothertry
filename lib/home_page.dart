import 'package:anothertry/chat_screen.dart';
import 'package:anothertry/theme.dart';
import 'package:anothertry/page_transition.dart';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'dart:convert';
import 'package:flutter_speed_dial/flutter_speed_dial.dart';
import 'package:anothertry/add_task_page.dart';
import 'package:anothertry/Widgtes/DueTasksCard.dart';
import 'package:anothertry/Widgtes/ToDoList.dart';
import 'package:anothertry/Widgtes/SmartFocusCard.dart';
import 'package:anothertry/Widgtes/ToDoListState.dart';


class HomePage extends StatefulWidget {
  const HomePage({super.key});

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> {
  @override
  void initState() {
    super.initState();
    _checkForNewWeek();
  }

  void _checkForNewWeek() async {
    final prefs = await SharedPreferences.getInstance();
    final lastShownDateString = prefs.getString('newWeekDialogLastShown');
    final now = DateTime.now();

    if (lastShownDateString != null) {
      final lastShownDate = DateTime.parse(lastShownDateString);
      if (now.difference(lastShownDate).inDays < 7) {
        return;
      }
    }

    if (now.weekday == DateTime.monday) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        showDialog(
          context: context,
          builder: (context) => AlertDialog(
            title: const Text('New Week, New Plan?'),
            content: const Text('Would you like to generate a new timetable for the week?'),
            actions: [
              TextButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('No'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.push(
                    context,
                    CustomPageTransition(child: const ChatScreen()),
                  );
                },
                child: const Text('Yes'),
              ),
            ],
          ),
        );
      });
      await prefs.setString('newWeekDialogLastShown', now.toIso8601String());
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(AppTheme.baseline),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Card(
              // Card styling now inherited from AppTheme.darkTheme.cardTheme
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.baseline),
                child: DueTasksCard(),
              ),
            ),
            const SizedBox(height: AppTheme.gutter),
            Card(
              // Card styling now inherited from AppTheme.darkTheme.cardTheme
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.baseline),
                child: SmartFocusCard(),
              ),
            ),
            const SizedBox(height: AppTheme.gutter),
            // ToDo List Card
            Card(
              // Card styling now inherited from AppTheme.darkTheme.cardTheme
              child: Padding(
                padding: const EdgeInsets.all(AppTheme.baseline),
                child: ToDoListWidget(),
              ),
            ),
            const SizedBox(height: AppTheme.gutter),

          ],
        ),
      ),
      floatingActionButton: Padding(
        padding: const EdgeInsets.only(bottom: 60.0),
        child: FloatingActionButton(
          heroTag: 'home_fab',
          onPressed: () {
            Navigator.push(
              context,
              CustomPageTransition(child: const AddTaskPage()),
            );
          },
          // Background and foreground colors are now controlled by AppTheme.floatingActionButtonTheme
          child: const Icon(Icons.add),
        ),
      ),
    );
  }
}
