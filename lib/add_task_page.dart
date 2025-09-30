import 'dart:convert';
import 'package:anothertry/services/gemini_service.dart';
import 'package:anothertry/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:anothertry/Widgtes/ToDoListState.dart';

class AddTaskPage extends StatefulWidget {
  final int? timeSlot;
  final int? day;
  final Todo? initialTask; // New parameter for editing existing tasks

  const AddTaskPage({super.key, this.timeSlot, this.day, this.initialTask});

  @override
  State<AddTaskPage> createState() => _AddTaskPageState();
}

class _AddTaskPageState extends State<AddTaskPage> {
  final _formKey = GlobalKey<FormState>();
  final _titleController = TextEditingController();
  final _subtaskController = TextEditingController();
  String? _selectedProject = 'Personal';
  DateTime? _selectedDate;
  String? _selectedPriority = 'Low'; // Changed to String? with default
  String? _selectedRecurrence; // New field for recurrence
  DateTime? _selectedRecurrenceEndDate; // New field for recurrence end date
  String _selectedTaskCategory = 'Shallow Work'; // New field for task category
  int? _durationMinutes; // New field for task duration
  final List<Subtask> _subtasks = [];
  bool _isAnalyzing = false;

  @override
  void initState() {
    super.initState();
    if (widget.initialTask != null) {
      _titleController.text = widget.initialTask!.title;
      _durationMinutes = widget.initialTask!.durationMinutes; // Initialize duration
      _selectedProject = widget.initialTask!.project;
      _selectedDate = widget.initialTask!.dueDate;
      _selectedPriority = widget.initialTask!.priority;
      _subtasks.addAll(widget.initialTask!.subtasks);
      _selectedRecurrence = widget.initialTask!.recurrence;
      _selectedRecurrenceEndDate = widget.initialTask!.recurrenceEndDate;
      _selectedTaskCategory = widget.initialTask!.taskCategory ?? 'Shallow Work'; // Initialize task category, providing default if null
    } else if (widget.timeSlot != null && widget.day != null) {
      final now = DateTime.now();
      final startOfWeek = now.subtract(Duration(days: now.weekday - 1));
      _selectedDate = startOfWeek
          .add(Duration(days: widget.day!, hours: widget.timeSlot! + 8));
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.initialTask == null ? 'Add New Task' : 'Edit Task',
          style: Theme.of(context).appBarTheme.titleTextStyle, // Use theme's titleTextStyle
        ),
        // flexibleSpace removed to use theme's AppBarTheme
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _saveTask,
        label: const Text('Save Task'),
        icon: const Icon(Icons.save),
        // Background and foreground colors are now controlled by AppTheme.floatingActionButtonTheme
      ),
      body: Padding(
        padding: const EdgeInsets.all(AppTheme.baseline),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _titleController,
                      decoration: const InputDecoration(
                        labelText: 'Task Title',
                        // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
                      ),
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Please enter a title';
                        }
                        return null;
                      },
                    ),
                  ),
                  IconButton(
                    icon: _isAnalyzing
                        ? CircularProgressIndicator(color: Theme.of(context).colorScheme.primary)
                        : Icon(Icons.auto_awesome, color: Theme.of(context).colorScheme.primary),
                    onPressed: _analyzeTask,
                  ),
                ],
              ),
              const SizedBox(height: AppTheme.gutter),
              DropdownButtonFormField<String>(
                value: _selectedProject,
                decoration: const InputDecoration(
                  labelText: 'Project/List',
                  // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
                ),
                items: ['Personal', 'Work', 'Shopping']
                    .map((label) => DropdownMenuItem(
                          value: label,
                          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedProject = value;
                  });
                },
              ),
              const SizedBox(height: AppTheme.gutter),
              ListTile(
                // contentPadding removed to allow for theme's default or more spacing
                title: Text(_selectedDate == null
                    ? 'Select Due Date'
                    : 'Due: ${_selectedDate!.toLocal().toString().split(' ')[0]}',
                    style: Theme.of(context).textTheme.titleMedium,
                ),
                trailing: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                onTap: _pickDate,
              ),
              const SizedBox(height: AppTheme.gutter),
              Text('Priority', style: Theme.of(context).textTheme.titleMedium), // Use titleMedium for section headings
              const SizedBox(height: AppTheme.baseline / 2), // Add small spacing
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                children: ['Low', 'Medium', 'High', 'Critical'].map((priority) {
                  return ChoiceChip(
                    label: Text(priority),
                    selected: _selectedPriority == priority,
                    onSelected: (selected) {
                      setState(() {
                        _selectedPriority = selected ? priority : null;
                      });
                    },
                    selectedColor: Theme.of(context).colorScheme.primary.withOpacity(0.2),
                    labelStyle: Theme.of(context).textTheme.labelLarge!.copyWith(
                      color: _selectedPriority == priority
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
                    ),
                    side: BorderSide(
                      color: _selectedPriority == priority
                          ? Theme.of(context).colorScheme.primary
                          : Theme.of(context).colorScheme.onSurface.withOpacity(0.3),
                    ),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(AppTheme.cornerRadius / 2), // Slightly less rounded for chips
                    ),
                    backgroundColor: Theme.of(context).colorScheme.surface, // Elevated background for unselected chips
                  );
                }).toList(),
              ),
              const SizedBox(height: AppTheme.gutter),
              DropdownButtonFormField<String>(
                value: _selectedRecurrence,
                decoration: const InputDecoration(
                  labelText: 'Repeat',
                  // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
                ),
                items: ['Never', 'Daily', 'Weekly', 'Monthly', 'Yearly']
                    .map((label) => DropdownMenuItem(
                          value: label == 'Never' ? null : label,
                          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
                        ))
                    .toList(),
                onChanged: (value) {
                  setState(() {
                    _selectedRecurrence = value;
                    if (value != null) {
                      _pickRecurrenceEndDate();
                    } else {
                      _selectedRecurrenceEndDate = null;
                    }
                  });
                },
              ),
              if (_selectedRecurrence != null) ...[
                const SizedBox(height: AppTheme.baseline), // Add spacing for recurrence end date
                ListTile(
                  // contentPadding removed
                  title: Text(_selectedRecurrenceEndDate == null
                      ? 'Select Recurrence End Date'
                      : 'Repeats until: ${_selectedRecurrenceEndDate!.toLocal().toString().split(' ')[0]}',
                      style: Theme.of(context).textTheme.titleMedium,
                  ),
                  trailing: Icon(Icons.calendar_today, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
                  onTap: _pickRecurrenceEndDate,
                ),
              ],
              const SizedBox(height: AppTheme.gutter),
              DropdownButtonFormField<String>(
                value: _selectedTaskCategory, // Bind to _selectedTaskCategory
                decoration: const InputDecoration(
                  labelText: 'Task Category',
                  // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
                ),
                items: ['Deep Work', 'Shallow Work', 'Creative Work']
                    .map((label) => DropdownMenuItem(
                          value: label,
                          child: Text(label, style: Theme.of(context).textTheme.bodyMedium),
                        ))
                    .toList(),
                onChanged: (String? value) { // Explicitly define value as nullable String
                  setState(() {
                    _selectedTaskCategory = value!; // Assert that value is not null
                  });
                },
              ),
              const SizedBox(height: AppTheme.gutter),
              TextFormField(
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Duration (minutes)',
                  hintText: 'e.g., 25 for Pomodoro',
                  // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
                ),
                initialValue: _durationMinutes?.toString(),
                onChanged: (value) {
                  setState(() {
                    _durationMinutes = int.tryParse(value);
                  });
                },
              ),
              const SizedBox(height: AppTheme.gutter),
              Text('Sub-tasks', style: Theme.of(context).textTheme.titleMedium), // Use titleMedium for section headings
              const SizedBox(height: AppTheme.baseline / 2), // Add small spacing
              Column( // Added Column to ensure proper rendering of dynamically added subtasks
                children: _buildSubtaskList(),
              ),
              Row(
                children: [
                  Expanded(
                    child: TextField(
                      controller: _subtaskController,
                      decoration: const InputDecoration(
                        hintText: 'Add a sub-task',
                        // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
                      ),
                    ),
                  ),
                  IconButton(
                    icon: Icon(Icons.add, color: Theme.of(context).colorScheme.primary),
                    onPressed: _addSubtask,
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  List<Widget> _buildSubtaskList() {
    return _subtasks
        .asMap()
        .map((index, subtask) => MapEntry(
              index,
              ListTile(
                leading: const Icon(Icons.subdirectory_arrow_right),
                title: Text(subtask.title),
                trailing: IconButton(
                  icon: const Icon(Icons.close),
                  onPressed: () {
                    setState(() {
                      _subtasks.removeAt(index);
                    });
                  },
                ),
              ),
            ))
        .values
        .toList();
  }

  void _addSubtask() {
    if (_subtaskController.text.isNotEmpty) {
      setState(() {
        _subtasks.add(Subtask(title: _subtaskController.text));
        _subtaskController.clear();
      });
    }
  }

  Future<void> _pickDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? DateTime.now(),
      firstDate: DateTime(2000),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != _selectedDate) {
      setState(() {
        _selectedDate = pickedDate;
      });
    }
  }

  Future<void> _pickRecurrenceEndDate() async {
    final pickedDate = await showDatePicker(
      context: context,
      initialDate: _selectedRecurrenceEndDate ?? DateTime.now(),
      firstDate: DateTime.now(),
      lastDate: DateTime(2101),
    );
    if (pickedDate != null && pickedDate != _selectedRecurrenceEndDate) {
      setState(() {
        _selectedRecurrenceEndDate = pickedDate;
      });
    }
  }

  Future<void> _analyzeTask() async {
    if (_titleController.text.isEmpty) {
      return;
    }
    setState(() {
      _isAnalyzing = true;
    });
    try {
      final geminiService = Provider.of<GeminiService>(context, listen: false);
      final response = await geminiService.analyzeTask(_titleController.text);
      final decoded = jsonDecode(response);
      if (decoded is Map<String, dynamic>) {
        setState(() {
          _selectedPriority = decoded['priority'] as String?;
          final subtasks = decoded['subtasks'] as List<dynamic>?;
          if (subtasks != null) {
            _subtasks.clear();
            _subtasks.addAll(
                subtasks.map((title) => Subtask(title: title as String)));
          }
        });
      }
    } catch (e) {
      // Handle error
    } finally {
      setState(() {
        _isAnalyzing = false;
      });
    }
  }

  void _saveTask() {
    if (_formKey.currentState!.validate()) {
      final toDoListState = Provider.of<ToDoListState>(context, listen: false);
      if (widget.initialTask != null) {
        // Update existing task
        final updatedTodo = Todo(
          id: widget.initialTask!.id, // Keep the original ID
          title: _titleController.text,
          project: _selectedProject,
          dueDate: _selectedDate,
          priority: _selectedPriority ?? 'Low', // Ensure a non-null String is passed
          subtasks: _subtasks,
          isDone: widget.initialTask!.isDone, // Preserve original status
          recurrence: _selectedRecurrence,
          recurrenceEndDate: _selectedRecurrenceEndDate,
          taskCategory: _selectedTaskCategory, // Use the selected task category
          durationMinutes: _durationMinutes, // Include duration
        );
        toDoListState.updateTodo(updatedTodo);
      } else {
        // Add new task
        final newTodo = Todo(
          title: _titleController.text,
          project: _selectedProject,
          dueDate: _selectedDate,
          priority: _selectedPriority ?? 'Low', // Ensure a non-null String is passed
          subtasks: _subtasks,
          recurrence: _selectedRecurrence,
          recurrenceEndDate: _selectedRecurrenceEndDate,
          taskCategory: _selectedTaskCategory, // Use the selected task category
          durationMinutes: _durationMinutes, // Include duration
        );
        toDoListState.addTodo(newTodo);
      }
      Navigator.of(context).pop();
    }
  }
}
