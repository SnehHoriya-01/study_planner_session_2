import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app_settings.dart';
import 'settings_screen.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final prefs = await SharedPreferences.getInstance();

  final initialDarkMode = prefs.getBool('dark_mode') ?? false;
  final initialLoggedIn = prefs.getBool('logged_in') ?? false;
  final initialStudentName = prefs.getString('student_name') ?? 'Student';

  runApp(StudyPlannerApp(
    initialDarkMode: initialDarkMode,
    initialLoggedIn: initialLoggedIn,
    initialStudentName: initialStudentName,
  ));
}

class StudyPlannerApp extends StatefulWidget {
  final bool initialDarkMode;
  final bool initialLoggedIn;
  final String initialStudentName;

  const StudyPlannerApp({
    super.key,
    required this.initialDarkMode,
    required this.initialLoggedIn,
    required this.initialStudentName,
  });

  @override
  State<StudyPlannerApp> createState() => _StudyPlannerAppState();
}

class _StudyPlannerAppState extends State<StudyPlannerApp> {
  late AppSettings _settings;

  @override
  void initState() {
    super.initState();
    _settings = AppSettings(
      darkMode: widget.initialDarkMode,
      loggedIn: widget.initialLoggedIn,
      studentName: widget.initialStudentName,
    );
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: _settings,
      builder: (context, _) {
        return MaterialApp(
          title: 'Study Planner',
          themeMode: _settings.darkMode ? ThemeMode.dark : ThemeMode.light,
          theme: ThemeData.light(useMaterial3: true),
          darkTheme: ThemeData.dark(useMaterial3: true),
          home: HomeScreen(settings: _settings),
        );
      },
    );
  }
}

class HomeScreen extends StatefulWidget {
  final AppSettings settings;
  const HomeScreen({super.key, required this.settings});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  bool _internetAvailable = true;
  bool _loading = false;
  List<String> _tasks = [];
  List<String> _cachedTasks = [];
  bool _showOfflineBanner = false;

  final List<String> _initialTasks = [
    'Maths - Trigonometry - 45 min',
    'Physics - Optics - 30 min',
    'Chemistry - Organic - 60 min',
    'Biology - Genetics - 40 min',
    'English - Grammar - 25 min',
    'History - World War II - 50 min',
  ];

  Future<void> _fetchTasks() async {
    setState(() {
      _loading = true;
      _showOfflineBanner = false;
    });

    if (_internetAvailable) {
      await Future.delayed(const Duration(seconds: 2));
      if (mounted) {
        setState(() {
          _tasks = List.from(_initialTasks);
          _cachedTasks = List.from(_initialTasks);
          _loading = false;
        });
      }
    } else {
      if (mounted) {
        setState(() {
          _loading = false;
          if (_cachedTasks.isNotEmpty) {
            _tasks = List.from(_cachedTasks);
            _showOfflineBanner = true;
          } else {
            _tasks = [];
            _showOfflineBanner = false;
          }
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return ListenableBuilder(
      listenable: widget.settings,
      builder: (context, _) {
        final loggedIn = widget.settings.loggedIn;
        final studentName = widget.settings.studentName;

        return Scaffold(
          appBar: AppBar(
            title: Text('Hi, $studentName'),
            actions: [
              IconButton(
                icon: const Icon(Icons.settings),
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => SettingsScreen(settings: widget.settings),
                    ),
                  );
                },
              ),
            ],
          ),
          body: Padding(
            padding: const EdgeInsets.all(16.0),
            child: Column(
              children: [
                SwitchListTile(
                  title: const Text('Internet available'),
                  value: _internetAvailable,
                  onChanged: (val) {
                    setState(() {
                      _internetAvailable = val;
                    });
                  },
                ),
                const SizedBox(height: 10),
                if (!loggedIn)
                  const Padding(
                    padding: EdgeInsets.all(16.0),
                    child: Text(
                      'Please log in',
                      style: TextStyle(fontSize: 18, color: Colors.red),
                    ),
                  )
                else
                  ElevatedButton(
                    onPressed: _loading ? null : _fetchTasks,
                    child: const Text('Fetch my tasks'),
                  ),
                const SizedBox(height: 15),
                if (_showOfflineBanner)
                  Container(
                    width: double.infinity,
                    color: Colors.orange,
                    padding: const EdgeInsets.all(8),
                    child: const Text(
                      'Offline: showing last copy',
                      style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      textAlign: TextAlign.center,
                    ),
                  ),
                const SizedBox(height: 10),
                Expanded(
                  child: _loading
                      ? const Center(child: CircularProgressIndicator())
                      : _tasks.isEmpty
                          ? Center(
                              child: Text(
                                !_internetAvailable && _cachedTasks.isEmpty
                                    ? 'No internet and no saved data'
                                    : 'No tasks fetched yet.',
                              ),
                            )
                          : ListView.builder(
                              itemCount: _tasks.length,
                              itemBuilder: (context, index) {
                                return Card(
                                  child: ListTile(
                                    leading: const Icon(Icons.book),
                                    title: Text(_tasks[index]),
                                  ),
                                );
                              },
                            ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
