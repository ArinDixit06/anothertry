import 'package:flutter/material.dart';

class TaskStatisticsPage extends StatelessWidget {
  const TaskStatisticsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Task Statistics'),
      ),
      body: const Center(
        child: Text('Task Statistics Content'),
      ),
    );
  }
}
