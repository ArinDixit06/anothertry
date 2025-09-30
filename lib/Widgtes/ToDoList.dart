import 'package:anothertry/pages/note_details_page.dart';
import 'package:anothertry/page_transition.dart';
import 'package:anothertry/theme.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart'; // Import for DateFormat
import 'package:shared_preferences/shared_preferences.dart'; // Import for SharedPreferences
import 'dart:convert'; // Import for jsonDecode
import 'package:collection/collection.dart'; // Import for firstWhereOrNull
import 'package:anothertry/models/note.dart'; // Import Note model
import 'ToDoListState.dart';

enum TaskFilter { due, completed }

class ToDoListWidget extends StatefulWidget {
  const ToDoListWidget({super.key});

  @override
  State<ToDoListWidget> createState() => _ToDoListWidgetState();
}

class _ToDoListWidgetState extends State<ToDoListWidget> with SingleTickerProviderStateMixin {
  late AnimationController _animationController;
  TaskFilter _currentFilter = TaskFilter.due;

  @override
  void initState() {
    super.initState();
    _animationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animationController.forward();
  }

  @override
  void dispose() {
    _animationController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Consumer<ToDoListState>(
      builder: (context, toDoListState, child) {
        final filteredTodos = _currentFilter == TaskFilter.due
            ? toDoListState.todos.where((todo) => !todo.isDone).toList()
            : toDoListState.todos.where((todo) => todo.isDone).toList();

        return Column(
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _currentFilter = TaskFilter.due;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _currentFilter == TaskFilter.due
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surface,
                    foregroundColor: _currentFilter == TaskFilter.due
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  child: const Text('Due Tasks'),
                ),
                const SizedBox(width: AppTheme.baseline),
                ElevatedButton(
                  onPressed: () {
                    setState(() {
                      _currentFilter = TaskFilter.completed;
                    });
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: _currentFilter == TaskFilter.completed
                        ? Theme.of(context).colorScheme.primary
                        : Theme.of(context).colorScheme.surface,
                    foregroundColor: _currentFilter == TaskFilter.completed
                        ? Theme.of(context).colorScheme.onPrimary
                        : Theme.of(context).colorScheme.onSurface,
                  ),
                  child: const Text('Completed Tasks'),
                ),
              ],
            ),
            const SizedBox(height: AppTheme.baseline),
            ListView.builder(
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              itemCount: filteredTodos.length,
              itemBuilder: (context, index) {
                final todo = filteredTodos[index];
                return FadeTransition(
                  opacity: Tween<double>(begin: 0.0, end: 1.0).animate(
                    CurvedAnimation(
                      parent: _animationController,
                      curve: Interval(
                        (index / filteredTodos.length),
                        1.0,
                        curve: Curves.easeIn,
                      ),
                    ),
                  ),
                  child: SlideTransition(
                    position: Tween<Offset>(
                      begin: const Offset(0.0, 0.5),
                      end: Offset.zero,
                    ).animate(
                      CurvedAnimation(
                        parent: _animationController,
                        curve: Interval(
                          (index / filteredTodos.length),
                          1.0,
                          curve: Curves.easeOut,
                        ),
                      ),
                    ),
                    child: TodoCard(
                      todo: todo,
                      onToggle: () => toDoListState.toggleTodoStatus(toDoListState.todos.indexOf(todo)),
                      onDelete: () => toDoListState.deleteTodo(toDoListState.todos.indexOf(todo)),
                      onAddSubtask: (subtask) =>
                          toDoListState.addSubtask(toDoListState.todos.indexOf(todo), subtask),
                      onToggleSubtask: (subtaskIndex) =>
                          toDoListState.toggleSubtaskStatus(toDoListState.todos.indexOf(todo), subtaskIndex),
                      onLinkNote: (noteId) {
                        final updatedTodo = todo;
                        updatedTodo.linkedNoteIds.add(noteId);
                        toDoListState.updateTodo(updatedTodo);
                      },
                      onUnlinkNote: (noteId) {
                        final updatedTodo = todo;
                        updatedTodo.linkedNoteIds.remove(noteId);
                        toDoListState.updateTodo(updatedTodo);
                      },
                    ),
                  ),
                );
              },
            ),
          ],
        );
      },
    );
  }
}

class TodoCard extends StatefulWidget {
  final Todo todo;
  final VoidCallback onToggle;
  final VoidCallback onDelete;
  final Function(Subtask) onAddSubtask;
  final Function(int) onToggleSubtask;
  final Function(String) onLinkNote;
  final Function(String) onUnlinkNote;

  const TodoCard({
    super.key,
    required this.todo,
    required this.onToggle,
    required this.onDelete,
    required this.onAddSubtask,
    required this.onToggleSubtask,
    required this.onLinkNote,
    required this.onUnlinkNote,
  });

  @override
  State<TodoCard> createState() => _TodoCardState();
}

class _TodoCardState extends State<TodoCard> with SingleTickerProviderStateMixin {
  bool _isHovering = false;
  late AnimationController _controller;
  late Animation<double> _scaleAnimation;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 200),
    );
    _scaleAnimation = Tween<double>(begin: 1.0, end: 1.02).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeOut),
    );
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Color _getPriorityColor(String priority) {
    switch (priority) {
      case 'Low':
        return AppTheme.lowColor;
      case 'Medium':
        return AppTheme.mediumColor;
      case 'High':
        return AppTheme.highColor;
      case 'Critical':
        return AppTheme.criticalColor;
      default:
        return Colors.grey;
    }
  }

  Color _getTaskCategoryColor(String category) {
    switch (category) {
      case 'Deep Work':
        return AppTheme.primaryColor; // A strong color for deep work
      case 'Shallow Work':
        return AppTheme.lowColor; // A lighter color for shallow work
      case 'Creative Work':
        return AppTheme.mediumColor; // A distinct color for creative work
      default:
        return Colors.grey;
    }
  }

  @override
  Widget build(BuildContext context) {
    final priorityColor = _getPriorityColor(widget.todo.priority);
    final categoryColor = _getTaskCategoryColor(widget.todo.taskCategory); // Get category color

    return MouseRegion(
      onEnter: (_) {
        if (!_isHovering) {
          setState(() => _isHovering = true);
          _controller.forward();
        }
      },
      onExit: (_) {
        if (_isHovering) {
          setState(() => _isHovering = false);
          _controller.reverse();
        }
      },
      child: AnimatedBuilder(
        animation: _scaleAnimation,
        builder: (context, child) {
          return Transform.scale(
            scale: _scaleAnimation.value,
            child: child,
          );
        },
        child: Card(
          // Card styling now inherited from AppTheme.darkTheme.cardTheme
          child: AnimatedContainer( // Use AnimatedContainer for smooth border radius and color changes
            duration: const Duration(milliseconds: 200),
            decoration: BoxDecoration(
              borderRadius: BorderRadius.circular(AppTheme.cornerRadius), // Use AppTheme.cornerRadius directly
              border: Border(
                left: BorderSide(
                  color: priorityColor,
                  width: 5,
                ),
              ),
            ),
            child: Column(
              children: [
                InkWell(
                  onTap: widget.onToggle,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(AppTheme.cornerRadius), // Use AppTheme.cornerRadius directly
                    topRight: Radius.circular(AppTheme.cornerRadius), // Use AppTheme.cornerRadius directly
                  ),
                  child: Padding(
                    padding: const EdgeInsets.all(AppTheme.baseline),
                    child: LayoutBuilder(
                      builder: (context, constraints) {
                        if (constraints.maxWidth < 400) {
                          return _buildSmallScreenLayout(categoryColor); // Pass categoryColor
                        } else {
                          return _buildLargeScreenLayout(categoryColor); // Pass categoryColor
                        }
                      },
                    ),
                  ),
                ),
                if (widget.todo.subtasks.isNotEmpty)
                  _buildSubtaskList(),
                if (widget.todo.linkedNoteIds.isNotEmpty)
                  _buildLinkedNotesList(context),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildLargeScreenLayout(Color categoryColor) {
    return Row(
      children: [
        Checkbox(
          value: widget.todo.isDone,
          onChanged: (value) => widget.onToggle(),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
          activeColor: Theme.of(context).colorScheme.primary, // Use theme primary color
        ),
        const SizedBox(width: AppTheme.baseline),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                widget.todo.title,
                style: Theme.of(context).textTheme.titleMedium!.copyWith(
                      decoration: widget.todo.isDone
                          ? TextDecoration.lineThrough
                          : TextDecoration.none,
                    ),
              ),
              if (widget.todo.subtasks.isNotEmpty) ...[
                const SizedBox(height: AppTheme.baseline / 2),
                LinearProgressIndicator(
                  value: widget.todo.subtasks.isEmpty
                      ? 0.0
                      : widget.todo.subtasks.where((s) => s.isDone).fold(0, (sum, s) => sum + s.value) /
                          widget.todo.subtasks.fold(0, (sum, s) => sum + s.value),
                  backgroundColor: Theme.of(context).colorScheme.surface,
                  valueColor: AlwaysStoppedAnimation<Color>(
                      _getPriorityColor(widget.todo.priority)),
                ),
              ],
              const SizedBox(height: AppTheme.baseline / 4),
              Row(
                children: [
                  if (widget.todo.project != null)
                    _buildProjectBadge(widget.todo.project!),
                  if (widget.todo.project != null) const SizedBox(width: AppTheme.baseline / 2),
                  _buildPriorityTag(widget.todo.priority),
                  if (widget.todo.dueDate != null) ...[
                    const SizedBox(width: AppTheme.baseline / 2),
                    _buildDueDateTag(widget.todo.dueDate!),
                  ],
                  const SizedBox(width: AppTheme.baseline / 2), // Add spacing
                  _buildTaskCategoryTag(widget.todo.taskCategory, categoryColor), // Add task category tag
                ],
              ),
            ],
          ),
        ),
        const SizedBox(width: AppTheme.baseline),
        _buildActionIcons(),
      ],
    );
  }

  Widget _buildSmallScreenLayout(Color categoryColor) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Checkbox(
              value: widget.todo.isDone,
              onChanged: (value) => widget.onToggle(),
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(4)),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            const SizedBox(width: AppTheme.baseline),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    widget.todo.title,
                    style: Theme.of(context).textTheme.titleMedium!.copyWith(
                          decoration: widget.todo.isDone
                              ? TextDecoration.lineThrough
                              : TextDecoration.none,
                        ),
                  ),
                  if (widget.todo.subtasks.isNotEmpty) ...[
                    const SizedBox(height: AppTheme.baseline / 2),
                    LinearProgressIndicator(
                      value: widget.todo.subtasks.isEmpty
                          ? 0.0
                          : widget.todo.subtasks.where((s) => s.isDone).fold(0, (sum, s) => sum + s.value) /
                              widget.todo.subtasks.fold(0, (sum, s) => sum + s.value),
                      backgroundColor: Theme.of(context).colorScheme.surface,
                      valueColor: AlwaysStoppedAnimation<Color>(
                          _getPriorityColor(widget.todo.priority)),
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: AppTheme.baseline / 2),
        Padding(
          padding: const EdgeInsets.only(left: AppTheme.baseline * 3), // Adjusted padding
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  if (widget.todo.project != null)
                    _buildProjectBadge(widget.todo.project!),
                  if (widget.todo.project != null) const SizedBox(width: AppTheme.baseline / 2),
                  _buildPriorityTag(widget.todo.priority),
                ],
              ),
              if (widget.todo.dueDate != null) ...[
                const SizedBox(height: AppTheme.baseline / 2),
                _buildDueDateTag(widget.todo.dueDate!),
              ],
              const SizedBox(height: AppTheme.baseline / 2), // Add spacing
              _buildTaskCategoryTag(widget.todo.taskCategory, categoryColor), // Add task category tag
            ],
          ),
        ),
        const SizedBox(height: AppTheme.baseline / 2),
        Align(
          alignment: Alignment.centerRight,
          child: _buildActionIcons(),
        ),
      ],
    );
  }

  Widget _buildProjectBadge(String projectName) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline / 2, vertical: AppTheme.baseline / 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface, // Use theme surface color
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.work_outline, size: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
          const SizedBox(width: AppTheme.baseline / 4),
          Text(
            projectName,
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildPriorityTag(String priority) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline / 2, vertical: AppTheme.baseline / 4),
      decoration: BoxDecoration(
        color: _getPriorityColor(priority).withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        border: Border.all(color: _getPriorityColor(priority).withOpacity(0.3)),
      ),
      child: Text(
        'Priority: $priority',
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: _getPriorityColor(priority),
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildDueDateTag(DateTime dueDate) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline / 2, vertical: AppTheme.baseline / 4),
      decoration: BoxDecoration(
        color: Theme.of(context).colorScheme.surface,
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        border: Border.all(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.2)),
      ),
      child: Row(
        children: [
          Icon(Icons.calendar_today, size: 14, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
          const SizedBox(width: AppTheme.baseline / 4),
          Text(
            'Due: ${DateFormat('MMM dd, yyyy').format(dueDate)}',
            style: Theme.of(context).textTheme.bodySmall!.copyWith(color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
          ),
        ],
      ),
    );
  }

  Widget _buildTaskCategoryTag(String category, Color color) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: AppTheme.baseline / 2, vertical: AppTheme.baseline / 4),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Text(
        category,
        style: Theme.of(context).textTheme.bodySmall!.copyWith(
              color: color,
              fontWeight: FontWeight.bold,
            ),
      ),
    );
  }

  Widget _buildActionIcons() {
    return Opacity(
      opacity: widget.todo.isDone ? 0.5 : 1.0,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Tooltip(
            message: 'Add Subtask',
            child: IconButton(
              icon: Icon(Icons.add_circle_outline, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
              onPressed: widget.todo.isDone ? null : _showAddSubtaskDialog,
            ),
          ),
          Tooltip(
            message: 'Link Note',
            child: IconButton(
              icon: Icon(Icons.note_add_outlined, color: Theme.of(context).colorScheme.onSurface.withOpacity(0.7)),
              onPressed: widget.todo.isDone ? null : () => _showLinkNoteDialog(context),
            ),
          ),
          Tooltip(
            message: 'Delete Task',
            child: IconButton(
              icon: Icon(Icons.delete_outline, color: Theme.of(context).colorScheme.error),
              onPressed: widget.onDelete,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildSubtaskList() {
    return ExpansionTile(
      title: Text(
        '${widget.todo.subtasks.length} Subtasks',
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
      ),
      children: [
        ...widget.todo.subtasks.asMap().entries.map((entry) {
          final index = entry.key;
          final subtask = entry.value;
          return ListTile(
            leading: Checkbox(
              value: subtask.isDone,
              onChanged: (value) => widget.onToggleSubtask(index),
              activeColor: Theme.of(context).colorScheme.primary,
            ),
            title: Text(
              subtask.title,
              style: Theme.of(context).textTheme.bodyMedium!.copyWith(
                    decoration: subtask.isDone ? TextDecoration.lineThrough : null,
                    color: Theme.of(context).colorScheme.onSurface,
                  ),
            ),
          );
        }),
      ],
    );
  }

  Widget _buildLinkedNotesList(BuildContext context) {
    return ExpansionTile(
      title: Text(
        'Linked Notes (${widget.todo.linkedNoteIds.length})',
        style: Theme.of(context).textTheme.bodyMedium!.copyWith(fontWeight: FontWeight.bold),
      ),
      children: widget.todo.linkedNoteIds.map((noteId) {
        // In a real app, you'd fetch the Note object by ID from your NoteState/Provider
        // For now, we'll just display the ID or a placeholder
        return FutureBuilder<Note?>(
          future: _getNoteById(context, noteId),
          builder: (context, snapshot) {
            if (snapshot.connectionState == ConnectionState.waiting) {
              return const ListTile(
                title: Text('Loading note...'),
              );
            } else if (snapshot.hasError) {
              return ListTile(
                title: Text('Error loading note: ${snapshot.error}'),
              );
            } else if (snapshot.hasData && snapshot.data != null) {
              final linkedNote = snapshot.data!;
              return ListTile(
                title: Text(linkedNote.title),
                trailing: IconButton(
                  icon: const Icon(Icons.link_off),
                  onPressed: () => widget.onUnlinkNote(linkedNote.title),
                ),
                onTap: () async {
                  // Navigate to note details page
                  await Navigator.push(
                    context,
                    CustomPageTransition(
                      child: NoteDetailsPage(
                        note: linkedNote,
                        index: -1, // Index is not relevant when navigating from a linked task
                      ),
                    ),
                  );
                },
              );
            } else {
              return ListTile(
                title: Text('Note not found (ID: $noteId)'),
                trailing: IconButton(
                  icon: const Icon(Icons.link_off),
                  onPressed: () => widget.onUnlinkNote(noteId),
                ),
              );
            }
          },
        );
      }).toList(),
    );
  }

  Future<Note?> _getNoteById(BuildContext context, String noteId) async {
    // This is a placeholder. In a real app, you'd have a NoteState or NoteService
    // that can fetch notes by ID.
    final prefs = await SharedPreferences.getInstance();
    final String? notesString = prefs.getString('notes');
    if (notesString != null) {
      final List<dynamic> notesJson = jsonDecode(notesString);
      final notes = notesJson.map((json) => Note.fromJson(json)).toList();
      return notes.firstWhereOrNull((note) => note.title == noteId);
    }
    return null;
  }

  void _showAddSubtaskDialog() {
    final subtaskController = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Add a new subtask'),
        content: TextField(
          controller: subtaskController,
          autofocus: true,
          decoration: InputDecoration(
            hintText: 'Enter your subtask here',
            // Border and focusedBorder are now handled by InputDecorationTheme in AppTheme
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            style: TextButton.styleFrom(
              foregroundColor: Theme.of(context).colorScheme.onSurface.withOpacity(0.7),
            ),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () {
              if (subtaskController.text.isNotEmpty) {
                widget.onAddSubtask(Subtask(title: subtaskController.text));
                Navigator.of(context).pop();
              }
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Theme.of(context).colorScheme.primary,
              foregroundColor: Theme.of(context).colorScheme.onPrimary,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(AppTheme.cornerRadius),
              ),
              elevation: 4,
            ),
            child: const Text('Add'),
          ),
        ],
      ),
    );
  }

  void _showLinkNoteDialog(BuildContext context) async {
    final prefs = await SharedPreferences.getInstance();
    final String? notesString = prefs.getString('notes');
    List<Note> availableNotes = [];
    if (notesString != null) {
      final List<dynamic> notesJson = jsonDecode(notesString);
      availableNotes = notesJson.map((json) => Note.fromJson(json)).toList();
    }

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Link a Note'),
        content: SizedBox(
          width: double.maxFinite,
          child: ListView.builder(
            shrinkWrap: true,
            itemCount: availableNotes.length,
            itemBuilder: (context, index) {
              final note = availableNotes[index];
              final isLinked = widget.todo.linkedNoteIds.contains(note.title);
              return ListTile(
                title: Text(note.title),
                trailing: isLinked
                    ? const Icon(Icons.link)
                    : const Icon(Icons.link_off),
                onTap: () {
                  if (isLinked) {
                    widget.onUnlinkNote(note.title);
                  } else {
                    widget.onLinkNote(note.title);
                  }
                  Navigator.of(context).pop();
                },
              );
            },
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
        ],
      ),
    );
  }
}
