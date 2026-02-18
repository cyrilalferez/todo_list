import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorSchemeSeed: Colors.deepPurple,
        useMaterial3: true,
      ),
      home: const TodoListScreen(),
    );
  }
}

class TodoItem {
  String title;
  bool isCompleted;
  String priority;
  String category;
  DateTime? dueDate;

  TodoItem({
    required this.title,
    this.isCompleted = false,
    required this.priority,
    required this.category,
    this.dueDate,
  });

  Map<String, dynamic> toMap() => {
        'title': title,
        'isCompleted': isCompleted,
        'priority': priority,
        'category': category,
        'dueDate': dueDate?.toIso8601String(),
      };

  factory TodoItem.fromMap(Map<String, dynamic> map) => TodoItem(
        title: map['title'],
        isCompleted: map['isCompleted'],
        priority: map['priority'],
        category: map['category'],
        dueDate:
            map['dueDate'] != null ? DateTime.parse(map['dueDate']) : null,
      );
}

class TodoListScreen extends StatefulWidget {
  const TodoListScreen({super.key});

  @override
  State<TodoListScreen> createState() => _TodoListScreenState();
}

class _TodoListScreenState extends State<TodoListScreen> {
  final List<TodoItem> _tasks = [];
  final TextEditingController _controller = TextEditingController();

  String _selectedPriority = 'Medium';
  String _selectedCategory = 'Personal';
  DateTime? _selectedDate;

  @override
  void initState() {
    super.initState();
    _loadTasks();
  }

  Color _priorityColor(String priority) {
    switch (priority) {
      case 'High':
        return Colors.red;
      case 'Low':
        return Colors.green;
      default:
        return Colors.orange;
    }
  }

  Future<void> _saveTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data =
        _tasks.map((task) => jsonEncode(task.toMap())).toList();
    prefs.setStringList('tasks', data);
  }

  Future<void> _loadTasks() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('tasks');
    if (data != null) {
      setState(() {
        _tasks.clear();
        _tasks.addAll(
          data.map((e) =>
              TodoItem.fromMap(jsonDecode(e))),
        );
      });
    }
  }

  void _addTask() {
    final text = _controller.text.trim();
    if (text.isEmpty) return;

    setState(() {
      _tasks.add(
        TodoItem(
          title: text,
          priority: _selectedPriority,
          category: _selectedCategory,
          dueDate: _selectedDate,
        ),
      );
    });

    _controller.clear();
    _selectedDate = null;
    _saveTasks();
  }

  void _toggleTask(int index) {
    setState(() {
      _tasks[index].isCompleted =
          !_tasks[index].isCompleted;
    });
    _saveTasks();
  }

  void _removeTask(int index) {
    setState(() {
      _tasks.removeAt(index);
    });
    _saveTasks();
  }

  Future<void> _pickDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: DateTime.now(),
      firstDate: DateTime(2023),
      lastDate: DateTime(2100),
    );

    if (picked != null) {
      setState(() {
        _selectedDate = picked;
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text(
          "My To-Do List",
          style: TextStyle(
              fontSize: 22, fontWeight: FontWeight.bold),
        ),
      ),
      body: Column(
        children: [
          const SizedBox(height: 10),

          
          Text(
            "You have ${_tasks.length} tasks",
            style: const TextStyle(
                fontSize: 18, fontWeight: FontWeight.w500),
          ),

          const SizedBox(height: 10),

          Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                TextField(
                  controller: _controller,
                  decoration: const InputDecoration(
                    hintText: "Enter your task",
                    border: OutlineInputBorder(),
                  ),
                ),
                const SizedBox(height: 10),

                Row(
                  children: [
                    Expanded(
                      child: DropdownButton<String>(
                        value: _selectedPriority,
                        isExpanded: true,
                        items: ['High', 'Medium', 'Low']
                            .map((p) => DropdownMenuItem(
                                  value: p,
                                  child: Text(p),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedPriority = value!;
                          });
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: DropdownButton<String>(
                        value: _selectedCategory,
                        isExpanded: true,
                        items: [
                          'Work',
                          'Personal',
                          'Shopping',
                          'School',
                          'Other'
                        ]
                            .map((c) => DropdownMenuItem(
                                  value: c,
                                  child: Text(c),
                                ))
                            .toList(),
                        onChanged: (value) {
                          setState(() {
                            _selectedCategory = value!;
                          });
                        },
                      ),
                    ),
                  ],
                ),

                const SizedBox(height: 10),

                Row(
                  children: [
                    ElevatedButton(
                      onPressed: _pickDate,
                      child: const Text("Pick Due Date"),
                    ),
                    const SizedBox(width: 10),
                    if (_selectedDate != null)
                      Text(
                          "${_selectedDate!.toLocal()}"
                              .split(' ')[0]),
                  ],
                ),

                const SizedBox(height: 10),

                ElevatedButton(
                  onPressed: _addTask,
                  child: const Text("Add Task"),
                ),
              ],
            ),
          ),

          const Divider(),

          Expanded(
            child: ListView.builder(
              itemCount: _tasks.length,
              itemBuilder: (context, index) {
                final task = _tasks[index];

                return Card(
                  margin: const EdgeInsets.symmetric(
                      horizontal: 12, vertical: 4),
                  child: ListTile(
                    leading: Checkbox(
                      value: task.isCompleted,
                      onChanged: (_) =>
                          _toggleTask(index),
                    ),
                    title: Text(
                      task.title,
                      style: TextStyle(
                        decoration: task.isCompleted
                            ? TextDecoration.lineThrough
                            : null,
                      ),
                    ),
                    subtitle: Column(
                      crossAxisAlignment:
                          CrossAxisAlignment.start,
                      children: [
                        Text(
                          "Priority: ${task.priority}",
                          style: TextStyle(
                            color: _priorityColor(
                                task.priority),
                          ),
                        ),
                        Text(
                            "Category: ${task.category}"),
                        if (task.dueDate != null)
                          Text(
                              "Due: ${task.dueDate.toString().split(' ')[0]}"),
                      ],
                    ),
                    trailing: IconButton(
                      icon: const Icon(Icons.delete,
                          color: Colors.red),
                      onPressed: () =>
                          _removeTask(index),
                    ),
                  ),
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}
