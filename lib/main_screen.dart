import 'package:flutter/material.dart';
import 'package:anothertry/home_page.dart';
import 'package:anothertry/savednotepage.dart'; // Corrected import
import 'package:anothertry/chat_screen.dart';
import 'package:anothertry/schedule_page.dart';
import 'package:anothertry/focus_dashboard_page.dart'; // Import FocusDashboardPage
import 'package:anothertry/pages/reports_page.dart'; // Import ReportsPage
import 'package:anothertry/pages/task_statistics_page.dart'; // Import TaskStatisticsPage

class MainScreen extends StatefulWidget {
  const MainScreen({super.key});

  @override
  State<MainScreen> createState() => _MainScreenState();
}

class _MainScreenState extends State<MainScreen> {
  int _selectedIndex = 0;
  late PageController _pageController;

  @override
  void initState() {
    super.initState();
    _pageController = PageController(initialPage: _selectedIndex);
  }

  @override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
    _pageController.jumpToPage(index);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: PageView(
        controller: _pageController,
        onPageChanged: (index) {
          setState(() {
            _selectedIndex = index;
          });
        },
        children: [
          const HomePage(),
          const SavedNotesPage(), // Corrected class name
          const ChatScreen(),
          const SchedulePage(),
          const FocusDashboardPage(), // Add FocusDashboardPage
          const ReportsPage(), // Add ReportsPage
          const TaskStatisticsPage(), // Add TaskStatisticsPage
        ],
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.home),
            label: 'Home',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.note_add),
            label: 'Notes',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.chat),
            label: 'Chat',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule),
            label: 'Schedule',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.dashboard), // Icon for Focus Dashboard
            label: 'Focus',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart), // Icon for Reports
            label: 'Reports',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.analytics), // Icon for Task Statistics
            label: 'Statistics',
          ),
        ],
        currentIndex: _selectedIndex,
        selectedItemColor: Theme.of(context).colorScheme.primary,
        unselectedItemColor: Colors.grey,
        onTap: _onItemTapped,
      ),
    );
  }
}
