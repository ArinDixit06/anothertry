import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:uuid/uuid.dart'; // Import uuid package
 // Import NotificationService

class Subtask {
  String title;
  bool isDone;
  String priority; // New field for priority (Low, Medium, High, Critical)
  int value; // New field for calculated value

  Subtask({
    required this.title,
    this.isDone = false,
    this.priority = 'Low', // Default priority
    int? value,
  }) : value = value ?? _priorityToValue(priority); // Calculate value based on priority

  Map<String, dynamic> toJson() => {
        'title': title,
        'isDone': isDone,
        'priority': priority,
        'value': value,
      };

  factory Subtask.fromJson(Map<String, dynamic> json) => Subtask(
        title: json['title'],
        isDone: json['isDone'],
        priority: json['priority'] ?? 'Low',
        value: json['value'] ?? _priorityToValue(json['priority'] ?? 'Low'),
      );

  static int _priorityToValue(String priority) {
    switch (priority) {
      case 'Low':
        return 10;
      case 'Medium':
        return 25;
      case 'High':
        return 50;
      case 'Critical':
        return 100;
      default:
        return 10; // Default to Low
    }
  }
}

class Todo {
  final String id; // Unique ID for each Todo
  String title;
  bool isDone;
  String? project;
  DateTime? dueDate;
  String priority; // Changed to String for priority (Low, Medium, High, Critical)
  int value; // New field for calculated value
  List<Subtask> subtasks;
  String? recurrence; // New field for recurrence frequency (e.g., 'Daily', 'Weekly', 'Monthly')
  DateTime? recurrenceEndDate; // New field for recurrence end date
  String taskCategory; // New field for task categorization
  int? durationMinutes; // New field for task duration in minutes
  List<String> linkedNoteIds; // New field for linked note IDs

  Todo({
    String? id, // Make id optional in constructor for new Todos
    required this.title,
    this.isDone = false,
    this.project,
    this.dueDate,
    this.priority = 'Low', // Default priority
    int? value,
    List<Subtask>? subtasks,
    this.recurrence, // Initialize recurrence
    this.recurrenceEndDate, // Initialize recurrenceEndDate
    this.taskCategory = 'Shallow Work', // Default task category
    this.durationMinutes, // Initialize durationMinutes
    List<String>? linkedNoteIds, // Initialize linkedNoteIds
  })  : id = id ?? const Uuid().v4(), // Generate UUID if not provided
        value = value ?? _priorityToValue(priority), // Calculate value based on priority
        subtasks = subtasks ?? [],
        linkedNoteIds = linkedNoteIds ?? [];

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      other is Todo && runtimeType == other.runtimeType && id == other.id;

  @override
  int get hashCode => id.hashCode;

  Map<String, dynamic> toJson() => {
        'id': id, // Include id in JSON
        'title': title,
        'isDone': isDone,
        'project': project,
        'dueDate': dueDate?.toIso8601String(),
        'priority': priority,
        'value': value, // Include value in JSON
        'subtasks': subtasks.map((subtask) => subtask.toJson()).toList(),
        'recurrence': recurrence, // Include recurrence in JSON
        'recurrenceEndDate': recurrenceEndDate?.toIso8601String(), // Include recurrenceEndDate in JSON
        'taskCategory': taskCategory, // Include taskCategory in JSON
        'durationMinutes': durationMinutes, // Include durationMinutes in JSON
        'linkedNoteIds': linkedNoteIds, // Include linkedNoteIds in JSON
      };

  factory Todo.fromJson(Map<String, dynamic> json) => Todo(
        id: json['id'], // Deserialize id
        title: json['title'],
        isDone: json['isDone'],
        project: json['project'],
        dueDate: json['dueDate'] != null ? DateTime.parse(json['dueDate']) : null,
        priority: json['priority'] ?? 'Low', // Deserialize priority
        value: json['value'] ?? _priorityToValue(json['priority'] ?? 'Low'), // Deserialize value
        subtasks: (json['subtasks'] as List<dynamic>?)
            ?.map((subtaskJson) => Subtask.fromJson(subtaskJson))
            .toList(),
        recurrence: json['recurrence'], // Deserialize recurrence
        recurrenceEndDate: json['recurrenceEndDate'] != null
            ? DateTime.parse(json['recurrenceEndDate'])
            : null, // Deserialize recurrenceEndDate
        taskCategory: json['taskCategory'] ?? 'Shallow Work', // Deserialize taskCategory
        durationMinutes: json['durationMinutes'], // Deserialize durationMinutes
        linkedNoteIds: (json['linkedNoteIds'] as List<dynamic>?)?.map((id) => id as String).toList() ?? [], // Deserialize linkedNoteIds
      );

  static int _priorityToValue(String priority) {
    switch (priority) {
      case 'Low':
        return 10;
      case 'Medium':
        return 25;
      case 'High':
        return 50;
      case 'Critical':
        return 100;
      default:
        return 10; // Default to Low
    }
  }
}

class ToDoListState with ChangeNotifier {
  final List<Todo> _todos = [];

  ToDoListState() {
    _loadTodos();
  }

  List<Todo> get todos {
    // Sort todos: non-done tasks first, then by due date (earliest first), then completed tasks
    _todos.sort((a, b) {
      // Prioritize non-done tasks over done tasks
      if (a.isDone != b.isDone) {
        return a.isDone ? 1 : -1; // Done tasks come after non-done tasks
      }

      // If both are non-done or both are done, sort by dueDate
      if (a.dueDate != null && b.dueDate != null) {
        return a.dueDate!.compareTo(b.dueDate!);
      } else if (a.dueDate != null) {
        return -1; // Tasks with due dates come before tasks without
      } else if (b.dueDate != null) {
        return 1; // Tasks with due dates come before tasks without
      }
      return 0; // No change in order if no due dates
    });
    return _todos;
  }

  Future<void> _loadTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String? todosString = prefs.getString('todos');
    if (todosString != null) {
      final List<dynamic> todosJson = jsonDecode(todosString);
      _todos.clear();
      _todos.addAll(todosJson.map((json) => Todo.fromJson(json)).toList());
      notifyListeners();
    }
  }

  Future<void> _saveTodos() async {
    final prefs = await SharedPreferences.getInstance();
    final String todosString = jsonEncode(_todos.map((todo) => todo.toJson()).toList());
    await prefs.setString('todos', todosString);
  }

  void addTodo(Todo todo) {
    _todos.add(todo);
    _saveTodos();
    _scheduleNotifications(todo); // Schedule notifications for the new todo
    notifyListeners();
  }

  void updateTodo(Todo updatedTodo) {
    final index = _todos.indexWhere((todo) => todo.id == updatedTodo.id);
    if (index != -1) {
      _todos[index] = updatedTodo;
      _saveTodos();
      _scheduleNotifications(updatedTodo); // Reschedule notifications for updated todo
      notifyListeners();
    }
  }

  void addSubtask(int parentIndex, Subtask subtask) {
    _todos[parentIndex].subtasks.add(subtask);
    _saveTodos();
    notifyListeners();
  }

  void toggleTodoStatus(int index) {
    final todo = _todos[index];
    todo.isDone = !todo.isDone; // Toggle status

    // If the task is now done
    if (todo.isDone) {
      // Mark all subtasks as done if the parent task is done
      for (var subtask in todo.subtasks) {
        subtask.isDone = true;
      }


      // Handle recurrence
      if (todo.recurrence != null) {
        DateTime? nextDueDate = todo.dueDate;
        if (nextDueDate != null) {
          switch (todo.recurrence) {
            case 'Daily':
              nextDueDate = nextDueDate.add(const Duration(days: 1));
              break;
            case 'Weekly':
              nextDueDate = nextDueDate.add(const Duration(days: 7));
              break;
            case 'Monthly':
              nextDueDate = DateTime(nextDueDate.year, nextDueDate.month + 1, nextDueDate.day);
              break;
            case 'Yearly':
              nextDueDate = DateTime(nextDueDate.year + 1, todo.dueDate!.month, todo.dueDate!.day);
              break;
          }

          // Check if recurrence should continue
          if (todo.recurrenceEndDate == null || !nextDueDate.isAfter(todo.recurrenceEndDate!)) {
            // Update the existing todo for the next recurrence
            todo.dueDate = nextDueDate;
            todo.isDone = false; // Reset status for the next occurrence
            _scheduleNotifications(todo); // Schedule notifications for the next occurrence
          } else {
            // Recurrence ends, clear recurrence fields
            todo.recurrence = null;
            todo.recurrenceEndDate = null;
          }
        }
      }
    } else {
      // If task is marked undone, mark all subtasks as undone
      for (var subtask in todo.subtasks) {
        subtask.isDone = false;
      }
      _scheduleNotifications(todo); // Reschedule notifications if marked undone
    }

    _saveTodos();
    notifyListeners();
  }

  // Removed _addRecurringTodo as its logic is now integrated into toggleTodoStatus

  void toggleSubtaskStatus(int parentIndex, int subtaskIndex) {
    _todos[parentIndex].subtasks[subtaskIndex].isDone =
        !_todos[parentIndex].subtasks[subtaskIndex].isDone;

    if (_todos[parentIndex]
        .subtasks
        .every((subtask) => subtask.isDone)) {
      _todos[parentIndex].isDone = true;
    } else {
      _todos[parentIndex].isDone = false;
    }
    _saveTodos();
    notifyListeners();
  }

  void deleteTodo(int index) {
    final todo = _todos[index];
    _todos.removeAt(index);
    _saveTodos();
    notifyListeners();
  }

  void _scheduleNotifications(Todo todo) {
    if (todo.dueDate != null && !todo.isDone) {
      
      final now = DateTime.now();

      // Schedule notification for the due date
      final dueDate = DateTime(todo.dueDate!.year, todo.dueDate!.month, todo.dueDate!.day, 9, 0); // 9 AM on due date
      

      // Schedule notification for one day before the due date
      final dayBeforeDueDate = dueDate.subtract(const Duration(days: 1));
      
    } else {
      // If task is done or has no due date, cancel any existing notifications
      
    }
  }
}
