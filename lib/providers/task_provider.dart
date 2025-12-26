import 'package:flutter/foundation.dart';
import '../models/task.dart';
import '../services/task_service.dart';

class TaskProvider extends ChangeNotifier {
  final TaskService _taskService = TaskService();
  List<Task> _allTasks = [];
  bool _isLoading = false;

  List<Task> get allTasks => _allTasks;
  bool get isLoading => _isLoading;

  List<Task> get activeTasks =>
      _allTasks.where((task) => !task.isCompleted).toList();

  List<Task> get completedTasks =>
      _allTasks.where((task) => task.isCompleted).toList();

  Future<void> loadTasks() async {
    _isLoading = true;
    notifyListeners();

    _allTasks = await _taskService.getTasks();
    
    _isLoading = false;
    notifyListeners();
  }

  Future<void> addTask(Task task) async {
    await _taskService.addTask(task);
    await loadTasks();
  }

  Future<void> updateTask(Task task) async {
    await _taskService.updateTask(task);
    await loadTasks();
  }

  Future<void> deleteTask(String taskId) async {
    await _taskService.deleteTask(taskId);
    await loadTasks();
  }

  Future<void> toggleTaskCompletion(String taskId) async {
    await _taskService.toggleTaskCompletion(taskId);
    await loadTasks();
  }
}

