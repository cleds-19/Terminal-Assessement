import 'package:flutter/material.dart';

// ============================================================================
// WEEK 13: FLUTTER FOUNDATION (Entry Point, App Root & Immutable Data Model)
// ============================================================================

/// The main entry point of the Flutter application.
/// Calls [runApp] to inflate the root widget and attach it to the screen.
void main() {
  runApp(const TanglawStudyApp());
}

/// Data model representing a single study goal or peer-tutoring session.
/// Built as a structured class to ensure type safety across screens and forms.
class StudySession {
  final String id;
  final String title;
  final String subject;
  final String mentorOrPartner;
  final String targetTime;
  bool isCompleted;

  StudySession({
    required this.id,
    required this.title,
    required this.subject,
    required this.mentorOrPartner,
    required this.targetTime,
    this.isCompleted = false,
  });
}

/// Root widget configuring global theming and initial routing.
/// Uses a StatelessWidget because global theme settings remain constant.
class TanglawStudyApp extends StatelessWidget {
  const TanglawStudyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Tanglaw Study & Peer Hub',
      // WEEK 17 (Polish): Removes the debug banner for a clean, production-ready presentation.
      debugShowCheckedModeBanner: false,
      // WEEK 13 & 17: Material 3 theme seeded with NTC-inspired deep navy & gold tones
      // to ensure cohesive contrast, accessible typography, and visual polish.
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF1B365D), // Academic Deep Blue
          secondary: const Color(0xFFD99B26), // Torch / Tanglaw Gold
          brightness: Brightness.light,
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.grey.shade100,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
          ),
        ),
      ),
      home: const MainShellScreen(),
    );
  }
}

// ============================================================================
// WEEK 15 & 16: NAVIGATION SHELL & CENTRALIZED STATE MANAGEMENT
// ============================================================================

/// Primary application shell managing bottom tab navigation and shared session state.
/// Uses a StatefulWidget so changes made in the Add Form or Dashboard immediately
/// update across all tabs via [setState].
class MainShellScreen extends StatefulWidget {
  const MainShellScreen({super.key});

  @override
  State<MainShellScreen> createState() => _MainShellScreenState();
}

class _MainShellScreenState extends State<MainShellScreen> {
  // Tracks the active tab index for the bottom NavigationBar (Week 15).
  int _selectedTabIndex = 0;

  // Tracks the active category filter on the dashboard (Week 16).
  String _selectedCategory = 'All';

  // Initial seed data so the app opens with realistic, immediately testable content.
  final List<StudySession> _sessions = [
    StudySession(
      id: '1',
      title: 'Flutter State & Widget Tree Review',
      subject: 'Mobile Dev',
      mentorOrPartner: 'Peer Group A (Library 2F)',
      targetTime: 'Today, 2:00 PM',
      isCompleted: true,
    ),
    StudySession(
      id: '2',
      title: 'Database Normalization Peer Coaching',
      subject: 'Info Mgmt',
      mentorOrPartner: 'Maria Santos (Peer Tutor)',
      targetTime: 'Tomorrow, 10:30 AM',
      isCompleted: false,
    ),
    StudySession(
      id: '3',
      title: 'Milestone 3 Video Script Rehearsal',
      subject: 'Capstone',
      mentorOrPartner: 'Study Partner: Carlo R.',
      targetTime: 'Friday, 4:00 PM',
      isCompleted: false,
    ),
  ];

  /// WEEK 16 (State & Interactivity): Adds a new [StudySession] returned from
  /// the AddSessionScreen form and triggers a UI rebuild.
  void _addSession(StudySession newSession) {
    setState(() {
      _sessions.insert(0, newSession);
    });
  }

  /// WEEK 16 (State & Interactivity): Toggles completion status of a task
  /// and displays a non-intrusive SnackBar confirmation (Week 17).
  void _toggleSessionCompletion(String id) {
    setState(() {
      final index = _sessions.indexWhere((s) => s.id == id);
      if (index != -1) {
        _sessions[index].isCompleted = !_sessions[index].isCompleted;
      }
    });
  }

  /// WEEK 16 & 17 (Interactivity & Error/Undo Handling): Removes an item on swipe
  /// and provides an 'UNDO' action inside a SnackBar to prevent accidental data loss.
  void _deleteSessionWithUndo(StudySession session, int originalIndex) {
    setState(() {
      _sessions.removeAt(originalIndex);
    });

    ScaffoldMessenger.of(context).clearSnackBars();
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Removed "${session.title}"'),
        behavior: SnackBarBehavior.floating,
        action: SnackBarAction(
          label: 'UNDO',
          onPressed: () {
            setState(() {
              _sessions.insert(originalIndex, session);
            });
          },
        ),
      ),
    );
  }

  /// WEEK 15 (Navigation): Pushes the [AddSessionScreen] onto the navigation stack
  /// and awaits the newly created [StudySession] result upon form submission.
  Future<void> _navigateToAddForm() async {
    final StudySession? createdSession = await Navigator.push<StudySession>(
      context,
      MaterialPageRoute(
        builder: (context) => const AddSessionScreen(),
      ),
    );

    if (createdSession != null && mounted) {
      _addSession(createdSession);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Added "${createdSession.title}" to your planner!'),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    // Dynamically filters sessions based on the selected FilterChip (Week 16).
    final List<StudySession> filteredSessions = _selectedCategory == 'All'
        ? _sessions
        : _sessions.where((s) => s.subject == _selectedCategory).toList();

    // Computes real-time progress metrics for the static summary header (Week 14 & 16).
    final int completedCount = _sessions.where((s) => s.isCompleted).length;
    final double progressRatio =
        _sessions.isEmpty ? 0.0 : completedCount / _sessions.length;

    // Defines the two primary screens switched via the bottom NavigationBar.
    final List<Widget> pages = [
      StudyDashboardView(
        sessions: filteredSessions,
        totalCount: _sessions.length,
        completedCount: completedCount,
        progressRatio: progressRatio,
        selectedCategory: _selectedCategory,
        onCategoryChanged: (category) {
          setState(() => _selectedCategory = category);
        },
        onToggleComplete: _toggleSessionCompletion,
        onDelete: (session) {
          final originalIndex = _sessions.indexOf(session);
          if (originalIndex != -1) {
            _deleteSessionWithUndo(session, originalIndex);
          }
        },
      ),
      TanglawGuidelinesView(
        completedCount: completedCount,
        totalCount: _sessions.length,
      ),
    ];

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Tanglaw Study Hub',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
        centerTitle: false,
        elevation: 0,
      ),
      // SafeArea protects UI elements from notches and system status bars (Week 14).
      body: SafeArea(
        child: pages[_selectedTabIndex],
      ),
      // FloatingActionButton triggers Week 15 screen navigation to the Form page.
      floatingActionButton: _selectedTabIndex == 0
          ? FloatingActionButton.extended(
              onPressed: _navigateToAddForm,
              icon: const Icon(Icons.add_task),
              label: const Text('New Session'),
            )
          : null,
      // WEEK 15: Material 3 NavigationBar for multi-view switching.
      bottomNavigationBar: NavigationBar(
        selectedIndex: _selectedTabIndex,
        onDestinationSelected: (int index) {
          setState(() {
            _selectedTabIndex = index;
          });
        },
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Planner',
          ),
          NavigationDestination(
            icon: Icon(Icons.auto_awesome_outlined),
            selectedIcon: Icon(Icons.auto_awesome),
            label: 'TANGLAW Guide',
          ),
        ],
      ),
    );
  }
}

// ============================================================================
// WEEK 14 & 16: STATIC UI LAYOUTS + INTERACTIVE LIST & FILTERING
// ============================================================================

/// Displays the hero progress card, category filter chips, and interactive session list.
class StudyDashboardView extends StatelessWidget {
  final List<StudySession> sessions;
  final int totalCount;
  final int completedCount;
  final double progressRatio;
  final String selectedCategory;
  final ValueChanged<String> onCategoryChanged;
  final ValueChanged<String> onToggleComplete;
  final ValueChanged<StudySession> onDelete;

  const StudyDashboardView({
    super.key,
    required this.sessions,
    required this.totalCount,
    required this.completedCount,
    required this.progressRatio,
    required this.selectedCategory,
    required this.onCategoryChanged,
    required this.onToggleComplete,
    required this.onDelete,
  });

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final List<String> categories = ['All', 'Mobile Dev', 'Info Mgmt', 'Capstone'];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // WEEK 14 (Static UI): Hero summary banner built with Container, BoxDecoration,
        // Row, Column, and LinearProgressIndicator.
        Container(
          margin: const EdgeInsets.fromLTRB(16, 8, 16, 12),
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: [colorScheme.primary, colorScheme.primaryContainer],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(20),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Ang Karunungan ay Tanglaw',
                    style: TextStyle(
                      color: colorScheme.onPrimary.withOpacity(0.9),
                      fontSize: 12,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.8,
                    ),
                  ),
                  Icon(Icons.local_fire_department, color: colorScheme.secondary),
                ],
              ),
              const SizedBox(height: 8),
              Text(
                '$completedCount of $totalCount Sessions Completed',
                style: TextStyle(
                  color: colorScheme.onPrimary,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              ClipRRect(
                borderRadius: BorderRadius.circular(8),
                child: LinearProgressIndicator(
                  value: progressRatio,
                  minHeight: 8,
                  backgroundColor: Colors.white24,
                  valueColor: AlwaysStoppedAnimation<Color>(colorScheme.secondary),
                ),
              ),
            ],
          ),
        ),

        // WEEK 16 (Interactivity): Horizontal scrollable FilterChips to filter tasks by subject.
        SizedBox(
          height: 44,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: 16),
            itemCount: categories.length,
            separatorBuilder: (_, __) => const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final category = categories[index];
              final isSelected = selectedCategory == category;
              return FilterChip(
                label: Text(category),
                selected: isSelected,
                onSelected: (_) => onCategoryChanged(category),
              );
            },
          ),
        ),
        const SizedBox(height: 8),

        // WEEK 14 & 17: Scrollable task list with an empty-state fallback UI
        // so the screen never looks broken when a filter yields zero items.
        Expanded(
          child: sessions.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(32.0),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(
                          Icons.menu_book_outlined,
                          size: 64,
                          color: colorScheme.outline,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'No sessions in "$selectedCategory"',
                          style: Theme.of(context).textTheme.titleMedium,
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Tap "New Session" below to schedule a study block or peer mentoring meet-up.',
                          textAlign: TextAlign.center,
                          style: Theme.of(context).textTheme.bodyMedium?.copyWith(
                                color: colorScheme.onSurfaceVariant,
                              ),
                        ),
                      ],
                    ),
                  ),
                )
              : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 88),
                  itemCount: sessions.length,
                  itemBuilder: (context, index) {
                    final item = sessions[index];
                    // WEEK 16: Dismissible allows intuitive swipe-to-remove gestures.
                    return Dismissible(
                      key: ValueKey(item.id),
                      direction: DismissDirection.endToStart,
                      onDismissed: (_) => onDelete(item),
                      background: Container(
                        alignment: Alignment.centerRight,
                        padding: const EdgeInsets.only(right: 20),
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        decoration: BoxDecoration(
                          color: colorScheme.error,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Icon(Icons.delete_outline, color: colorScheme.onError),
                      ),
                      child: Card(
                        margin: const EdgeInsets.symmetric(vertical: 6),
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: ListTile(
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 16,
                            vertical: 8,
                          ),
                          leading: Checkbox(
                            value: item.isCompleted,
                            onChanged: (_) => onToggleComplete(item.id),
                          ),
                          title: Text(
                            item.title,
                            style: TextStyle(
                              fontWeight: FontWeight.w600,
                              decoration: item.isCompleted
                                  ? TextDecoration.lineThrough
                                  : null,
                            ),
                          ),
                          subtitle: Padding(
                            padding: const EdgeInsets.only(top: 6),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text('Partner/Mentor: ${item.mentorOrPartner}'),
                                const SizedBox(height: 4),
                                Row(
                                  children: [
                                    Container(
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 8,
                                        vertical: 2,
                                      ),
                                      decoration: BoxDecoration(
                                        color: colorScheme.secondaryContainer,
                                        borderRadius: BorderRadius.circular(6),
                                      ),
                                      child: Text(
                                        item.subject,
                                        style: TextStyle(
                                          fontSize: 11,
                                          fontWeight: FontWeight.bold,
                                          color: colorScheme.onSecondaryContainer,
                                        ),
                                      ),
                                    ),
                                    const SizedBox(width: 8),
                                    Icon(
                                      Icons.schedule,
                                      size: 14,
                                      color: colorScheme.onSurfaceVariant,
                                    ),
                                    const SizedBox(width: 4),
                                    Text(
                                      item.targetTime,
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}

// ============================================================================
// WEEK 15: NAVIGATION DESTINATION & VALIDATED FORM INPUTS
// ============================================================================

/// Secondary screen pushed via [Navigator.push] to create a new study session.
/// Demonstrates Form validation, TextEditingControllers, and DropdownButtonFormField.
class AddSessionScreen extends StatefulWidget {
  const AddSessionScreen({super.key});

  @override
  State<AddSessionScreen> createState() => _AddSessionScreenState();
}

class _AddSessionScreenState extends State<AddSessionScreen> {
  // GlobalKey uniquely identifies the Form widget and enables validation checks.
  final _formKey = GlobalKey<FormState>();

  final _titleController = TextEditingController();
  final _partnerController = TextEditingController();
  final _timeController = TextEditingController();
  String _selectedSubject = 'Mobile Dev';

  @override
  void dispose() {
    // Disposes controllers when leaving the screen to prevent memory leaks.
    _titleController.dispose();
    _partnerController.dispose();
    _timeController.dispose();
    super.dispose();
  }

  /// Validates all form fields; if valid, constructs a [StudySession] and pops
  /// back to the previous screen passing the new object as the route result.
  void _submitForm() {
    if (_formKey.currentState!.validate()) {
      final newSession = StudySession(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: _titleController.text.trim(),
        subject: _selectedSubject,
        mentorOrPartner: _partnerController.text.trim(),
        targetTime: _timeController.text.trim(),
      );
      Navigator.pop(context, newSession);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Schedule Study Session'),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(20),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(
                  'Plan a focused study goal or request help from a classmate.',
                  style: Theme.of(context).textTheme.bodyMedium,
                ),
                const SizedBox(height: 20),

                // Validated Topic / Goal Field
                TextFormField(
                  controller: _titleController,
                  decoration: const InputDecoration(
                    labelText: 'Study Topic or Goal *',
                    hintText: 'e.g., Form Validation Practice',
                    prefixIcon: Icon(Icons.topic_outlined),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().length < 4) {
                      return 'Please enter a topic (at least 4 characters).';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Subject Dropdown Selector
                DropdownButtonFormField<String>(
                  value: _selectedSubject,
                  decoration: const InputDecoration(
                    labelText: 'Course / Subject',
                    prefixIcon: Icon(Icons.school_outlined),
                  ),
                  items: const [
                    DropdownMenuItem(value: 'Mobile Dev', child: Text('Mobile Dev')),
                    DropdownMenuItem(value: 'Info Mgmt', child: Text('Info Mgmt')),
                    DropdownMenuItem(value: 'Capstone', child: Text('Capstone')),
                  ],
                  onChanged: (value) {
                    if (value != null) {
                      setState(() => _selectedSubject = value);
                    }
                  },
                ),
                const SizedBox(height: 16),

                // Peer Partner / Mentor Field
                TextFormField(
                  controller: _partnerController,
                  decoration: const InputDecoration(
                    labelText: 'Peer Tutor or Study Group *',
                    hintText: 'e.g., Solo Review or Classmate Name',
                    prefixIcon: Icon(Icons.people_outline),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please specify a study partner or "Solo Review".';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 16),

                // Target Schedule Field
                TextFormField(
                  controller: _timeController,
                  decoration: const InputDecoration(
                    labelText: 'Target Day & Time *',
                    hintText: 'e.g., Saturday, 3:00 PM',
                    prefixIcon: Icon(Icons.access_time),
                  ),
                  validator: (value) {
                    if (value == null || value.trim().isEmpty) {
                      return 'Please enter a target schedule.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: 28),

                FilledButton.icon(
                  onPressed: _submitForm,
                  icon: const Icon(Icons.check_circle_outline),
                  label: const Padding(
                    padding: EdgeInsets.symmetric(vertical: 14),
                    child: Text(
                      'Save to Study Planner',
                      style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ============================================================================
// WEEK 14 & 17: SECONDARY TAB SHOWCASING TANGLAW VALUES & POLISH
// ============================================================================

/// Static informational & reflective view connecting the app to NTC's TANGLAW values.
class TanglawGuidelinesView extends StatelessWidget {
  final int completedCount;
  final int totalCount;

  const TanglawGuidelinesView({
    super.key,
    required this.completedCount,
    required this.totalCount,
  });

  @override
  Widget build(BuildContext context) {
    return ListView(
      padding: const EdgeInsets.all(20),
      children: [
        Card(
          child: Padding(
            padding: const EdgeInsets.all(20),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'TANGLAW Learning Philosophy',
                  style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Inspired by National Teachers College’s motto "Ang Karunungan ay Tanglaw," '
                  'this app turns individual study tracking into collaborative peer mentoring—empowering '
                  'students to light the path for classmates who need academic support.',
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Card(
          child: ListTile(
            leading: const Icon(Icons.verified_outlined),
            title: const Text('Your Live Milestone Progress'),
            subtitle: Text(
              'You have completed $completedCount out of $totalCount scheduled study blocks.',
            ),
          ),
        ),
      ],
    );
  }
}