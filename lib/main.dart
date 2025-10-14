import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'screens/tasks_screen.dart';
import 'screens/habit_screen.dart';
import 'screens/mood_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/profile_screen.dart';

import 'providers/task_provider.dart';
import 'providers/habit_provider.dart';
import 'providers/mood_provider.dart';
import 'providers/navigation_provider.dart';

import 'models/task.dart';
import 'models/mood_entry.dart';
import 'models/habit.dart'; // ADD THIS IMPORT
import 'adapters/mood_adapter.dart';
import 'adapters/habit_adapter.dart'; // ADD THIS IMPORT
import 'services/storage_service.dart';
import 'services/mood_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  try {
    await Hive.initFlutter();

    // Register Task adapter
    if (!Hive.isAdapterRegistered(0)) {
      Hive.registerAdapter(TaskAdapter());
    }

    // Register Habit adapter - ADD THIS
    if (!Hive.isAdapterRegistered(1)) {
      Hive.registerAdapter(HabitAdapter());
    }

    // Register MoodEntry adapter
    if (!Hive.isAdapterRegistered(2)) {
      Hive.registerAdapter(MoodAdapter());
    }

    // Open Hive boxes
    await Hive.openBox<Task>('tasksBox');
    await Hive.openBox<Habit>('habitsBox'); // ADD THIS
    await Hive.openBox<MoodEntry>('moodsBox');

    print('✅ Hive initialized successfully');

    // Initialize services
    final storageService = StorageService();
    final moodService = MoodService();

    runApp(DayWiseApp(
      storageService: storageService,
      moodService: moodService,
    ));
  } catch (e) {
    print('❌ Initialization error: $e');
    // Fallback initialization
    runApp(DayWiseApp(
      storageService: StorageService(),
      moodService: MoodService(),
    ));
  }
}

class DayWiseApp extends StatelessWidget {
  final StorageService storageService;
  final MoodService moodService;

  const DayWiseApp({
    super.key,
    required this.storageService,
    required this.moodService,
  });

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => TaskProvider(storageService),
        ),
        ChangeNotifierProvider(create: (_) => HabitProvider()),
        ChangeNotifierProvider(
          create: (_) => MoodProvider(moodService),
        ),
        ChangeNotifierProvider(create: (_) => NavigationProvider()),
      ],
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'DayWise',
        theme: ThemeData(
          brightness: Brightness.light,
          primaryColor: const Color.fromARGB(255, 134, 192, 208),
          scaffoldBackgroundColor: Colors.white,
          appBarTheme: const AppBarTheme(
            backgroundColor: Color.fromARGB(255, 111, 176, 213),
            foregroundColor: Colors.white,
            elevation: 0,
          ),
          colorScheme: ColorScheme.fromSwatch().copyWith(
            primary: const Color.fromARGB(255, 111, 176, 213),
            secondary: const Color.fromARGB(255, 134, 192, 208),
          ),
        ),
        home: const RootPage(),
      ),
    );
  }
}

class RootPage extends StatelessWidget {
  const RootPage({super.key});

  @override
  Widget build(BuildContext context) {
    final navigationProvider = Provider.of<NavigationProvider>(context);
    final primaryColor = Theme.of(context).primaryColor;

    final List<Widget> screens = [
      const DashboardScreen(),
      const TasksScreen(),
      const HabitScreen(),
      const MoodScreen(),
      const ProfileScreen(),
    ];

    return Scaffold(
      body: SafeArea(
        child: IndexedStack(
          index: navigationProvider.currentIndex,
          children: screens,
        ),
      ),
      bottomNavigationBar: NavigationBar(
        selectedIndex: navigationProvider.currentIndex,
        onDestinationSelected: (index) => navigationProvider.changeTab(index),
        backgroundColor: Colors.white,
        indicatorColor: primaryColor.withOpacity(0.2),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.dashboard_outlined),
            selectedIcon: Icon(Icons.dashboard),
            label: 'Home',
          ),
          NavigationDestination(
            icon: Icon(Icons.list_alt_outlined),
            selectedIcon: Icon(Icons.list_alt),
            label: 'Tasks',
          ),
          NavigationDestination(
            icon: Icon(Icons.repeat_outlined),
            selectedIcon: Icon(Icons.repeat),
            label: 'Habits',
          ),
          NavigationDestination(
            icon: Icon(Icons.mood_outlined),
            selectedIcon: Icon(Icons.mood),
            label: 'Mood',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person),
            label: 'Profile',
          ),
        ],
      ),
    );
  }
}