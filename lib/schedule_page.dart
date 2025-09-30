import 'package:flutter/material.dart';
import 'package:syncfusion_flutter_calendar/calendar.dart';

class SchedulePage extends StatefulWidget {
  const SchedulePage({super.key});

  @override
  State<SchedulePage> createState() => _SchedulePageState();
}

class _SchedulePageState extends State<SchedulePage> {
  late MeetingDataSource _events;
  final List<Meeting> _meetingList = [];

  @override
  void initState() {
    _events = MeetingDataSource(_meetingList);
    super.initState();
  }

  void _addMeeting(Meeting meeting) {
    setState(() {
      _meetingList.add(meeting);
      _events = MeetingDataSource(_meetingList);
    });
  }

  Future<void> _showAddDialog(DateTime selectedDate) async {
    final titleController = TextEditingController();
    DateTime startTime = selectedDate;
    DateTime endTime = selectedDate.add(const Duration(hours: 1));
    Color taskColor = Colors.blue;
    RecurrenceType _selectedRecurrenceType = RecurrenceType.daily; // Default to daily, will adjust dropdown
    // Note: RecurrenceType.none is not available, so we'll use a boolean flag for "no recurrence"
    bool _isRecurring = false;

    await showDialog(
      context: context,
      builder: (ctx) {
        return StatefulBuilder(builder: (context, setStateDialog) {
          return AlertDialog(
            backgroundColor: Colors.black, // Dark background for the dialog
            title: const Text("Add Task", style: TextStyle(color: Colors.white)), // White text for title
            content: SingleChildScrollView(
              child: Column(
                children: [
                  TextField(
                    controller: titleController,
                    style: const TextStyle(color: Colors.white), // White text for input
                    decoration: const InputDecoration(
                      labelText: "Task Title",
                      labelStyle: TextStyle(color: Colors.white70), // White label text
                      enabledBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white70),
                      ),
                      focusedBorder: UnderlineInputBorder(
                        borderSide: BorderSide(color: Colors.white),
                      ),
                    ),
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Start: ", style: TextStyle(color: Colors.white)), // White text
                      TextButton(
                        child: Text("${startTime.hour}:${startTime.minute.toString().padLeft(2, '0')}", style: const TextStyle(color: Colors.white)), // White text
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(startTime),
                            builder: (BuildContext context, Widget? child) {
                              return Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: Colors.teal, // Header background color
                                    onPrimary: Colors.white, // Header text color
                                    surface: Colors.black, // Body background color
                                    onSurface: Colors.white, // Body text color
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(foregroundColor: Colors.white), // Button text color
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setStateDialog(() {
                              startTime = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, picked.hour, picked.minute);
                              endTime = startTime.add(const Duration(hours: 1));
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text("End: ", style: TextStyle(color: Colors.white)), // White text
                      TextButton(
                        child: Text("${endTime.hour}:${endTime.minute.toString().padLeft(2, '0')}", style: const TextStyle(color: Colors.white)), // White text
                        onPressed: () async {
                          final picked = await showTimePicker(
                            context: context,
                            initialTime: TimeOfDay.fromDateTime(endTime),
                            builder: (BuildContext context, Widget? child) {
                              return Theme(
                                data: ThemeData.dark().copyWith(
                                  colorScheme: const ColorScheme.dark(
                                    primary: Colors.teal, // Header background color
                                    onPrimary: Colors.white, // Header text color
                                    surface: Colors.black, // Body background color
                                    onSurface: Colors.white, // Body text color
                                  ),
                                  textButtonTheme: TextButtonThemeData(
                                    style: TextButton.styleFrom(foregroundColor: Colors.white), // Button text color
                                  ),
                                ),
                                child: child!,
                              );
                            },
                          );
                          if (picked != null) {
                            setStateDialog(() {
                              endTime = DateTime(selectedDate.year, selectedDate.month, selectedDate.day, picked.hour, picked.minute);
                            });
                          }
                        },
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Text("Color: ", style: TextStyle(color: Colors.white)), // White text
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.red),
                        onPressed: () => setStateDialog(() => taskColor = Colors.red),
                      ),
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.green),
                        onPressed: () => setStateDialog(() => taskColor = Colors.green),
                      ),
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.blue),
                        onPressed: () => setStateDialog(() => taskColor = Colors.blue),
                      ),
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.pink),
                        onPressed: () => setStateDialog(() => taskColor = Colors.pink),
                      ),
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.purple),
                        onPressed: () => setStateDialog(() => taskColor = Colors.purple),
                      ),
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.deepPurple),
                        onPressed: () => setStateDialog(() => taskColor = Colors.deepPurple),
                      ),
                      IconButton(
                        icon: const Icon(Icons.circle, color: Colors.teal),
                        onPressed: () => setStateDialog(() => taskColor = Colors.teal),
                      ),
                    ],
                  ),
                  Row(
                    children: [
                      const Text("Repeat: ", style: TextStyle(color: Colors.white)), // White text
                      Checkbox(
                        value: _isRecurring,
                        onChanged: (val) {
                          setStateDialog(() => _isRecurring = val ?? false);
                        },
                        checkColor: Colors.white, // White checkmark
                        activeColor: Colors.teal, // Active color for checkbox
                      ),
                      if (_isRecurring)
                        DropdownButton<RecurrenceType>(
                          value: _selectedRecurrenceType,
                          dropdownColor: Colors.black, // Dark background for dropdown
                          style: const TextStyle(color: Colors.white), // White text for dropdown items
                          onChanged: (RecurrenceType? newValue) {
                            setStateDialog(() {
                              _selectedRecurrenceType = newValue!;
                            });
                          },
                          items: const <DropdownMenuItem<RecurrenceType>>[
                            DropdownMenuItem(
                              value: RecurrenceType.daily,
                              child: Text("Daily", style: TextStyle(color: Colors.white)),
                            ),
                            DropdownMenuItem(
                              value: RecurrenceType.weekly,
                              child: Text("Weekly", style: TextStyle(color: Colors.white)),
                            ),
                            DropdownMenuItem(
                              value: RecurrenceType.monthly,
                              child: Text("Monthly", style: TextStyle(color: Colors.white)),
                            ),
                            DropdownMenuItem(
                              value: RecurrenceType.yearly,
                              child: Text("Yearly", style: TextStyle(color: Colors.white)),
                            ),
                          ],
                        ),
                    ],
                  )
                ],
              ),
            ),
            actions: [
              TextButton(
                child: const Text("Cancel", style: TextStyle(color: Colors.white)), // White text for button
                onPressed: () => Navigator.pop(context),
              ),
              ElevatedButton(
                style: ElevatedButton.styleFrom(backgroundColor: Colors.teal), // Dark button
                child: const Text("Add", style: TextStyle(color: Colors.white)), // White text for button
                onPressed: () {
                  String? rrule;
                  if (_isRecurring) {
                    // Manually construct RRULE string based on selected recurrence type
                    switch (_selectedRecurrenceType) {
                      case RecurrenceType.daily:
                        rrule = "FREQ=DAILY;INTERVAL=1";
                        break;
                      case RecurrenceType.weekly:
                        rrule = "FREQ=WEEKLY;INTERVAL=1";
                        break;
                      case RecurrenceType.monthly:
                        rrule = "FREQ=MONTHLY;INTERVAL=1";
                        break;
                      case RecurrenceType.yearly:
                        rrule = "FREQ=YEARLY;INTERVAL=1";
                        break;
                      default:
                        rrule = null;
                    }
                  }

                  _addMeeting(Meeting(
                    titleController.text,
                    startTime,
                    endTime,
                    taskColor,
                    rrule,
                  ));
                  Navigator.pop(context);
                },
              )
            ],
          );
        });
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text("Schedule"),
        toolbarHeight: 80.0, // Increased vertical size
        backgroundColor: Colors.black,
        foregroundColor: Colors.white, // Dark theme for AppBar
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _showAddDialog(DateTime.now()); // Pass current date for adding task
        },
        backgroundColor: Colors.teal, // Dark theme for floating button
        child: const Icon(Icons.add, color: Colors.white), // White icon
      ),
      body: SfCalendar(
        view: CalendarView.week,
        dataSource: _events,
        backgroundColor: Colors.black87, // Dark background for the calendar
        headerStyle: const CalendarHeaderStyle(
          textStyle: TextStyle(color: Colors.white), // White text for header
          backgroundColor: Colors.black,
        ),
        viewHeaderStyle: const ViewHeaderStyle(
          dayTextStyle: TextStyle(color: Colors.white), // White text for day headers
          dateTextStyle: TextStyle(color: Colors.white), // White text for date headers
        ),
      monthViewSettings: const MonthViewSettings(
        monthCellStyle: MonthCellStyle(
          textStyle: TextStyle(color: Colors.white), // White text for month cells
          trailingDatesTextStyle: TextStyle(color: Colors.white), // White for trailing dates
          leadingDatesTextStyle: TextStyle(color: Colors.white), // White for leading dates
        ),
      ),
      todayHighlightColor: Colors.teal, // Highlight today's date with teal
      selectionDecoration: BoxDecoration(
        color: Colors.teal.withOpacity(0.3), // Teal selection highlight
        border: Border.all(color: Colors.teal, width: 2),
        borderRadius: const BorderRadius.all(Radius.circular(4)),
      ),
      cellBorderColor: Colors.grey.withOpacity(0.5), // Light grey borders for cells
        onTap: (calendarTapDetails) {
          if (calendarTapDetails.targetElement == CalendarElement.calendarCell) {
            final DateTime selectedDate = calendarTapDetails.date!;
            _showAddDialog(selectedDate);
          }
        },
        showDatePickerButton: true,
        allowViewNavigation: true,
        allowedViews: const [
          CalendarView.day,
          CalendarView.week,
          CalendarView.month,
          CalendarView.schedule,
        ],
      ),
    );
  }
}

class Meeting {
  Meeting(this.eventName, this.from, this.to, this.background, this.recurrenceRule);

  String eventName;
  DateTime from;
  DateTime to;
  Color background;
  String? recurrenceRule;
}

class MeetingDataSource extends CalendarDataSource {
  MeetingDataSource(List<Meeting> source) {
    appointments = source;
  }

  @override
  DateTime getStartTime(int index) => appointments![index].from;

  @override
  DateTime getEndTime(int index) => appointments![index].to;

  @override
  String getSubject(int index) => appointments![index].eventName;

  @override
  Color getColor(int index) => appointments![index].background;

  @override
  String? getRecurrenceRule(int index) => appointments![index].recurrenceRule;
}
