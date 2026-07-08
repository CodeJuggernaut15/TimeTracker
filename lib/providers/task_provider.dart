import 'package:flutter/foundation.dart';

import '../models/task.dart';
import '../services/storage_service.dart';

/// Owns the list of tasks and persists changes through [StorageService].
class TaskProvider extends ChangeNotifier {
  final StorageService _storage;

  TaskProvider(this._storage);

  List<Task> get tasks => _storage.tasks;

  bool get isEmpty => tasks.isEmpty;

  Future<void> addTask(String name, int durationMinutes, {bool isSpecial = false, String rewardText = '', String category = 'General'}) async {
    final now = DateTime.now().millisecondsSinceEpoch;
    final task = Task(
      id: now.toString(),
      name: name.trim(),
      durationMinutes: durationMinutes,
      createdAt: now,
      isSpecial: isSpecial,
      rewardText: rewardText.trim(),
      category: category,
    );
    await _storage.saveTask(task);
    notifyListeners();
  }

  Future<void> updateTask(Task task, String name, int durationMinutes, {bool isSpecial = false, String rewardText = '', String category = 'General'}) async {
    task
      ..name = name.trim()
      ..durationMinutes = durationMinutes
      ..isSpecial = isSpecial
      ..rewardText = rewardText.trim()
      ..category = category;
    await _storage.saveTask(task);
    notifyListeners();
  }

  Future<void> toggleTaskCompletion(Task task) async {
    task.isCompleted = !task.isCompleted;
    await _storage.saveTask(task);
    notifyListeners();
  }

  Future<void> deleteTask(Task task) async {
    await _storage.deleteTask(task.id);
    notifyListeners();
  }
}
