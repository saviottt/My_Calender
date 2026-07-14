import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'package:table_calendar/table_calendar.dart';

import 'models/event.dart';
import 'widgets/add_event_dialog.dart';
import 'widgets/calendar_widget.dart';
import 'widgets/event_card.dart';

void main() {
  WidgetsFlutterBinding.ensureInitialized();
  runApp(const PremiumCalendarApp());
}

class PremiumCalendarApp extends StatefulWidget {
  const PremiumCalendarApp({Key? key}) : super(key: key);

  @override
  State<PremiumCalendarApp> createState() => _PremiumCalendarAppState();
}

class _PremiumCalendarAppState extends State<PremiumCalendarApp> {
  ThemeMode _themeMode = ThemeMode.dark;

  void _toggleTheme() {
    setState(() {
      _themeMode = _themeMode == ThemeMode.dark ? ThemeMode.light : ThemeMode.dark;
    });
  }

  @override
  Widget build(BuildContext context) {
    final baseDarkTheme = ThemeData.dark(useMaterial3: true);
    final baseLightTheme = ThemeData.light(useMaterial3: true);

    return MaterialApp(
      title: 'AeroCalendar',
      debugShowCheckedModeBanner: false,
      themeMode: _themeMode,
      theme: ThemeData(
        brightness: Brightness.light,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurple,
          brightness: Brightness.light,
          primary: Colors.deepPurple,
        ),
        scaffoldBackgroundColor: const Color(0xFFF6F8FC),
        textTheme: GoogleFonts.outfitTextTheme(baseLightTheme.textTheme),
        useMaterial3: true,
      ),
      darkTheme: ThemeData(
        brightness: Brightness.dark,
        colorScheme: ColorScheme.fromSeed(
          seedColor: Colors.deepPurpleAccent,
          brightness: Brightness.dark,
          primary: Colors.deepPurpleAccent,
        ),
        scaffoldBackgroundColor: const Color(0xFF0F0F15),
        textTheme: GoogleFonts.outfitTextTheme(baseDarkTheme.textTheme),
        useMaterial3: true,
      ),
      home: CalendarHomeScreen(
        onToggleTheme: _toggleTheme,
        currentThemeMode: _themeMode,
      ),
    );
  }
}

class CalendarHomeScreen extends StatefulWidget {
  final VoidCallback onToggleTheme;
  final ThemeMode currentThemeMode;

  const CalendarHomeScreen({
    Key? key,
    required this.onToggleTheme,
    required this.currentThemeMode,
  }) : super(key: key);

  @override
  State<CalendarHomeScreen> createState() => _CalendarHomeScreenState();
}

class _CalendarHomeScreenState extends State<CalendarHomeScreen> {
  late DateTime _selectedDay;
  late DateTime _focusedDay;
  CalendarFormat _calendarFormat = CalendarFormat.month;

  // Key is normalized date (year-month-day)
  Map<String, List<CalendarEvent>> _events = {};
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDay = DateTime(now.year, now.month, now.day);
    _focusedDay = now;
    _loadEvents();
  }

  String _normalizeKey(DateTime day) {
    return DateFormat('yyyy-MM-dd').format(day);
  }

  Future<void> _loadEvents() async {
    setState(() => _isLoading = true);
    try {
      final prefs = await SharedPreferences.getInstance();
      final eventsJson = prefs.getString('saved_events');
      if (eventsJson != null) {
        final Map<String, dynamic> decoded = json.decode(eventsJson) as Map<String, dynamic>;
        final Map<String, List<CalendarEvent>> loadedEvents = {};
        
        decoded.forEach((key, value) {
          final list = (value as List).map((item) {
            return CalendarEvent.fromJson(item as Map<String, dynamic>);
          }).toList();
          loadedEvents[key] = list;
        });

        setState(() {
          _events = loadedEvents;
          _isLoading = false;
        });
      } else {
        // No saved events, populate defaults
        _populateDefaultEvents();
      }
    } catch (e) {
      debugPrint('Error loading events: $e');
      _populateDefaultEvents();
    }
  }

  Future<void> _saveEvents() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final Map<String, dynamic> toEncode = {};
      _events.forEach((key, value) {
        toEncode[key] = value.map((e) => e.toJson()).toList();
      });
      await prefs.setString('saved_events', json.encode(toEncode));
    } catch (e) {
      debugPrint('Error saving events: $e');
    }
  }

  void _populateDefaultEvents() {
    final now = DateTime.now();
    final todayStr = _normalizeKey(now);
    final tomorrowStr = _normalizeKey(now.add(const Duration(days: 1)));
    final yesterdayStr = _normalizeKey(now.subtract(const Duration(days: 1)));
    final inThreeDaysStr = _normalizeKey(now.add(const Duration(days: 3)));

    final defaultEvents = {
      todayStr: [
        CalendarEvent(
          id: 'def-1',
          title: 'Project Review Meeting',
          description: 'Sync with the engineering and design teams on calendar dashboard specs.',
          dateTime: DateTime(now.year, now.month, now.day),
          category: 'Work',
          startHour: 10,
          startMinute: 0,
          endHour: 11,
          endMinute: 30,
          isSpecial: false,
        ),
        CalendarEvent(
          id: 'def-2',
          title: 'Evening Gym Session',
          description: 'Focus on cardio and high-intensity interval training.',
          dateTime: DateTime(now.year, now.month, now.day),
          category: 'Personal',
          startHour: 18,
          startMinute: 0,
          endHour: 19,
          endMinute: 15,
          isSpecial: false,
        ),
      ],
      tomorrowStr: [
        CalendarEvent(
          id: 'def-3',
          title: "Mom's Birthday Dinner",
          description: 'Gathering at the family house. Remember to pick up the flowers!',
          dateTime: DateTime(now.year, now.month, now.day).add(const Duration(days: 1)),
          category: 'Personal',
          startHour: 19,
          startMinute: 0,
          endHour: 21,
          endMinute: 30,
          isSpecial: true,
        ),
      ],
      yesterdayStr: [
        CalendarEvent(
          id: 'def-4',
          title: 'Dentist Checkup',
          description: 'Routine cleaning and dental consultation.',
          dateTime: DateTime(now.year, now.month, now.day).subtract(const Duration(days: 1)),
          category: 'Urgent',
          startHour: 14,
          startMinute: 0,
          endHour: 15,
          endMinute: 0,
          isSpecial: false,
        ),
      ],
      inThreeDaysStr: [
        CalendarEvent(
          id: 'def-5',
          title: 'Local Holiday Celebration',
          description: 'Festivities in the town square and fireworks display at night.',
          dateTime: DateTime(now.year, now.month, now.day).add(const Duration(days: 3)),
          category: 'Holiday',
          startHour: 9,
          startMinute: 0,
          endHour: 22,
          endMinute: 0,
          isSpecial: true,
        ),
      ],
    };

    setState(() {
      _events = defaultEvents;
      _isLoading = false;
    });
    _saveEvents();
  }

  List<CalendarEvent> _getEventsForDay(DateTime day) {
    final key = _normalizeKey(day);
    return _events[key] ?? [];
  }

  void _addOrUpdateEvent(CalendarEvent event) {
    final key = _normalizeKey(event.dateTime);
    setState(() {
      final dayEvents = _events[key] ?? [];
      
      // If it's an edit, replace the old event
      final index = dayEvents.indexWhere((e) => e.id == event.id);
      if (index != -1) {
        dayEvents[index] = event;
      } else {
        dayEvents.add(event);
      }
      
      // Sort events by start time
      dayEvents.sort((a, b) {
        final aMin = a.startHour * 60 + a.startMinute;
        final bMin = b.startHour * 60 + b.startMinute;
        return aMin.compareTo(bMin);
      });

      _events[key] = dayEvents;
    });
    _saveEvents();
  }

  void _deleteEvent(CalendarEvent event) {
    final key = _normalizeKey(event.dateTime);
    setState(() {
      final dayEvents = _events[key] ?? [];
      dayEvents.removeWhere((e) => e.id == event.id);
      if (dayEvents.isEmpty) {
        _events.remove(key);
      } else {
        _events[key] = dayEvents;
      }
    });
    _saveEvents();
  }

  void _resetToDefaults() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset Calendar?'),
        content: const Text('This will delete all custom events and restore the default demo events. Do you want to proceed?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Cancel'),
          ),
          TextButton(
            style: TextButton.styleFrom(foregroundColor: Colors.redAccent),
            onPressed: () {
              Navigator.of(context).pop();
              _populateDefaultEvents();
            },
            child: const Text('Reset'),
          ),
        ],
      ),
    );
  }

  void _showAddEventBottomSheet({CalendarEvent? eventToEdit}) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (context) {
        return AddEventDialog(
          initialDate: _selectedDay,
          eventToEdit: eventToEdit,
          onSave: _addOrUpdateEvent,
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final isDark = theme.brightness == Brightness.dark;
    final selectedDayEvents = _getEventsForDay(_selectedDay);

    return Scaffold(
      appBar: AppBar(
        title: Text(
          'AeroCalendar',
          style: GoogleFonts.outfit(
            fontWeight: FontWeight.bold,
            letterSpacing: 0.8,
          ),
        ),
        centerTitle: true,
        backgroundColor: Colors.transparent,
        elevation: 0,
        actions: [
          IconButton(
            icon: Icon(
              widget.currentThemeMode == ThemeMode.dark
                  ? Icons.light_mode_rounded
                  : Icons.dark_mode_rounded,
            ),
            tooltip: 'Toggle Theme',
            onPressed: widget.onToggleTheme,
          ),
          IconButton(
            icon: const Icon(Icons.refresh_rounded),
            tooltip: 'Reset Demo Data',
            onPressed: _resetToDefaults,
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : LayoutBuilder(
              builder: (context, constraints) {
                // Responsive layout: side-by-side on wide screens, stacked on narrow screens
                final isWide = constraints.maxWidth > 800;

                final calendarWidget = CustomCalendarWidget(
                  focusedDay: _focusedDay,
                  selectedDay: _selectedDay,
                  calendarFormat: _calendarFormat,
                  getEventsForDay: _getEventsForDay,
                  onDaySelected: (selectedDay, focusedDay) {
                    setState(() {
                      _selectedDay = DateTime(selectedDay.year, selectedDay.month, selectedDay.day);
                      _focusedDay = focusedDay;
                    });
                  },
                  onFormatChanged: (format) {
                    setState(() {
                      _calendarFormat = format;
                    });
                  },
                  onPageChanged: (focusedDay) {
                    setState(() {
                      _focusedDay = focusedDay;
                    });
                  },
                );

                final eventHeader = Padding(
                  padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 8),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'Agenda',
                            style: theme.textTheme.titleMedium?.copyWith(
                              fontWeight: FontWeight.bold,
                              letterSpacing: 0.5,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            DateFormat('EEEE, MMMM dd').format(_selectedDay),
                            style: theme.textTheme.bodySmall?.copyWith(
                              color: theme.textTheme.bodySmall?.color?.withOpacity(0.7),
                            ),
                          ),
                        ],
                      ),
                      TextButton.icon(
                        icon: const Icon(Icons.add, size: 18),
                        label: const Text('Add Event', style: TextStyle(fontWeight: FontWeight.bold)),
                        style: TextButton.styleFrom(
                          foregroundColor: theme.colorScheme.primary,
                          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        ),
                        onPressed: () => _showAddEventBottomSheet(),
                      ),
                    ],
                  ),
                );

                final eventListWidget = Expanded(
                  child: selectedDayEvents.isEmpty
                      ? Center(
                          child: SingleChildScrollView(
                            padding: const EdgeInsets.all(24),
                            child: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Container(
                                  padding: const EdgeInsets.all(20),
                                  decoration: BoxDecoration(
                                    color: theme.colorScheme.primary.withOpacity(0.05),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Icon(
                                    Icons.calendar_today_outlined,
                                    size: 48,
                                    color: theme.colorScheme.primary.withOpacity(0.4),
                                  ),
                                ),
                                const SizedBox(height: 16),
                                Text(
                                  'Clear Horizon',
                                  style: theme.textTheme.titleMedium?.copyWith(
                                    fontWeight: FontWeight.bold,
                                    letterSpacing: 0.5,
                                  ),
                                ),
                                const SizedBox(height: 6),
                                Text(
                                  'No events scheduled for this day.',
                                  textAlign: TextAlign.center,
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: theme.textTheme.bodyMedium?.color?.withOpacity(0.6),
                                  ),
                                ),
                                const SizedBox(height: 20),
                                ElevatedButton(
                                  onPressed: () => _showAddEventBottomSheet(),
                                  style: ElevatedButton.styleFrom(
                                    shape: RoundedRectangleBorder(
                                      borderRadius: BorderRadius.circular(12),
                                    ),
                                  ),
                                  child: const Text('Create Event'),
                                ),
                              ],
                            ),
                          ),
                        )
                      : ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: selectedDayEvents.length,
                          itemBuilder: (context, index) {
                            final event = selectedDayEvents[index];
                            return EventCard(
                              event: event,
                              onEdit: () => _showAddEventBottomSheet(eventToEdit: event),
                              onDelete: () => _deleteEvent(event),
                            );
                          },
                        ),
                );

                if (isWide) {
                  return Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: SingleChildScrollView(
                          child: calendarWidget,
                        ),
                      ),
                      VerticalDivider(
                        width: 1,
                        thickness: 1,
                        color: theme.dividerColor.withOpacity(0.5),
                      ),
                      Expanded(
                        flex: 4,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const SizedBox(height: 12),
                            eventHeader,
                            const SizedBox(height: 8),
                            eventListWidget,
                          ],
                        ),
                      ),
                    ],
                  );
                } else {
                  return Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      calendarWidget,
                      eventHeader,
                      const SizedBox(height: 4),
                      eventListWidget,
                    ],
                  );
                }
              },
            ),
      floatingActionButton: LayoutBuilder(
        builder: (context, constraints) {
          // Hide floating action button on desktop view since there's an 'Add Event' button
          final isWide = MediaQuery.of(context).size.width > 800;
          if (isWide) return const SizedBox.shrink();
          return FloatingActionButton(
            onPressed: () => _showAddEventBottomSheet(),
            tooltip: 'Add Event',
            backgroundColor: theme.colorScheme.primary,
            foregroundColor: Colors.white,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Icon(Icons.add),
          );
        },
      ),
    );
  }
}
