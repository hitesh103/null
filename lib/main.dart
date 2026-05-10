import 'dart:async';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:intl/intl.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(
    ChangeNotifierProvider(
      create: (context) => TaskProvider(),
      child: const NullApp(),
    ),
  );
}

class NullApp extends StatelessWidget {
  const NullApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'null',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        brightness: Brightness.dark,
        scaffoldBackgroundColor: Colors.black,
        textTheme: GoogleFonts.robotoMonoTextTheme(
          ThemeData.dark().textTheme,
        ).apply(
          bodyColor: Colors.white,
          displayColor: Colors.white,
        ),
      ),
      home: const HomeScreen(),
    );
  }
}

class Task {
  String id;
  String title;
  bool isCompleted;
  String category; // 'today', 'week', 'month'

  Task({
    required this.id,
    required this.title,
    this.isCompleted = false,
    required this.category,
  });

  Map<String, dynamic> toJson() => {
        'id': id,
        'title': title,
        'isCompleted': isCompleted,
        'category': category,
      };

  factory Task.fromJson(Map<String, dynamic> json) => Task(
        id: json['id'],
        title: json['title'],
        isCompleted: json['isCompleted'],
        category: json['category'],
      );
}

class TaskProvider with ChangeNotifier {
  List<Task> _tasks = [];
  List<Task> get tasks => _tasks;

  TaskProvider() {
    loadTasks();
  }

  Future<void> loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String? tasksJson = prefs.getString('tasks');
    if (tasksJson != null) {
      final List<dynamic> decoded = jsonDecode(tasksJson);
      _tasks = decoded.map((item) => Task.fromJson(item)).toList();
      notifyListeners();
    }
  }

  Future<void> saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final String encoded = jsonEncode(_tasks.map((t) => t.toJson()).toList());
    await prefs.setString('tasks', encoded);
  }

  void addTask(String title, String category) {
    final newTask = Task(
      id: DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      category: category,
    );
    _tasks.add(newTask);
    saveTasks();
    notifyListeners();
  }

  void toggleTask(String id) {
    final taskIndex = _tasks.indexWhere((t) => t.id == id);
    if (taskIndex != -1) {
      _tasks[taskIndex].isCompleted = !_tasks[taskIndex].isCompleted;
      saveTasks();
      notifyListeners();
    }
  }

  void deleteTask(String id) {
    _tasks.removeWhere((t) => t.id == id);
    saveTasks();
    notifyListeners();
  }

  List<Task> getTasksByCategory(String category) {
    return _tasks.where((t) => t.category == category).toList();
  }
}

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  late Timer _timer;
  DateTime _now = DateTime.now();

  @override
  void initState() {
    super.initState();
    _timer = Timer.periodic(const Duration(seconds: 1), (timer) {
      setState(() {
        _now = DateTime.now();
      });
    });
  }

  @override
  void dispose() {
    _timer.cancel();
    super.dispose();
  }

  double _getDayPercentage() {
    final startOfDay = DateTime(_now.year, _now.month, _now.day);
    final secondsElapsed = _now.difference(startOfDay).inSeconds;
    return (secondsElapsed / 86400) * 100;
  }

  double _getMonthPercentage() {
    final daysInMonth = DateTime(_now.year, _now.month + 1, 0).day;
    final dayOfMonth = _now.day;
    return (dayOfMonth / daysInMonth) * 100;
  }

  double _getYearPercentage() {
    final startOfYear = DateTime(_now.year, 1, 1);
    final daysInYear = DateTime(_now.year, 12, 31).difference(startOfYear).inDays + 1;
    final dayOfYear = _now.difference(startOfYear).inDays + 1;
    return (dayOfYear / daysInYear) * 100;
  }

  @override
  Widget build(BuildContext context) {
    final isMobile = MediaQuery.of(context).size.width < 800;

    return Scaffold(
      body: Padding(
        padding: const EdgeInsets.all(40.0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _buildHeader(),
            const SizedBox(height: 60),
            Expanded(
              child: isMobile
                  ? ListView(
                      children: [
                        _buildCategoryColumn('Today', 'today'),
                        const SizedBox(height: 40),
                        _buildCategoryColumn('This Week', 'week'),
                        const SizedBox(height: 40),
                        _buildCategoryColumn('This Month', 'month'),
                      ],
                    )
                  : Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(child: _buildCategoryColumn('Today', 'today')),
                        const SizedBox(width: 40),
                        Expanded(child: _buildCategoryColumn('This Week', 'week')),
                        const SizedBox(width: 40),
                        Expanded(child: _buildCategoryColumn('This Month', 'month')),
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildHeader() {
    final timeStr = DateFormat('HH:mm:ss').format(_now);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          timeStr,
          style: const TextStyle(
            fontSize: 80,
            fontWeight: FontWeight.bold,
            letterSpacing: -2,
          ),
        ),
        const SizedBox(height: 10),
        _buildPercentageRow('Day', _getDayPercentage()),
        _buildPercentageRow('Month', _getMonthPercentage()),
        _buildPercentageRow('Year', _getYearPercentage()),
      ],
    );
  }

  Widget _buildPercentageRow(String label, double percentage) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 4.0),
      child: Text(
        '$label: ${percentage.toStringAsFixed(2)}%',
        style: const TextStyle(
          fontSize: 16,
          color: Colors.white70,
        ),
      ),
    );
  }

  Widget _buildCategoryColumn(String title, String category) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              title,
              style: const TextStyle(
                fontSize: 24,
                fontWeight: FontWeight.bold,
                decoration: TextDecoration.underline,
              ),
            ),
            IconButton(
              icon: const Icon(Icons.add, color: Colors.white, size: 20),
              onPressed: () => _showAddTaskDialog(category),
            ),
          ],
        ),
        const SizedBox(height: 20),
        Consumer<TaskProvider>(
          builder: (context, provider, child) {
            final tasks = provider.getTasksByCategory(category);
            return Column(
              children: tasks.map((task) => _buildTaskItem(task)).toList(),
            );
          },
        ),
      ],
    );
  }

  Widget _buildTaskItem(Task task) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8.0),
      child: Row(
        children: [
          Checkbox(
            value: task.isCompleted,
            onChanged: (_) => context.read<TaskProvider>().toggleTask(task.id),
            side: const BorderSide(color: Colors.white, width: 2),
            checkColor: Colors.black,
            activeColor: Colors.white,
          ),
          Expanded(
            child: Text(
              task.title,
              style: TextStyle(
                fontSize: 18,
                decoration: task.isCompleted ? TextDecoration.lineThrough : null,
                color: task.isCompleted ? Colors.white38 : Colors.white,
              ),
            ),
          ),
          IconButton(
            icon: const Icon(Icons.close, color: Colors.white38, size: 18),
            onPressed: () => context.read<TaskProvider>().deleteTask(task.id),
          ),
        ],
      ),
    );
  }

  void _showAddTaskDialog(String category) {
    final controller = TextEditingController();
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.black,
        shape: RoundedRectangleBorder(
          side: const BorderSide(color: Colors.white, width: 1),
          borderRadius: BorderRadius.circular(0),
        ),
        title: Text(
          'Add Task to $category',
          style: const TextStyle(color: Colors.white),
        ),
        content: TextField(
          controller: controller,
          autofocus: true,
          style: const TextStyle(color: Colors.white),
          decoration: const InputDecoration(
            enabledBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
            focusedBorder: UnderlineInputBorder(
              borderSide: BorderSide(color: Colors.white),
            ),
          ),
          onSubmitted: (value) {
            if (value.isNotEmpty) {
              context.read<TaskProvider>().addTask(value, category);
              Navigator.pop(context);
            }
          },
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancel', style: TextStyle(color: Colors.white70)),
          ),
          TextButton(
            onPressed: () {
              if (controller.text.isNotEmpty) {
                context.read<TaskProvider>().addTask(controller.text, category);
                Navigator.pop(context);
              }
            },
            child: const Text('Add', style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}
