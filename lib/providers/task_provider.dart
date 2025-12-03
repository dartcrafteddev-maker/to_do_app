import 'package:flutter/material.dart';
import 'package:hive/hive.dart';
import '../models/task.dart';

class TaskProvider with ChangeNotifier {
  List<Task> _task = [];
  late Box<Task> _taskBox;

  List<Task> get tasks => _task;

  TaskProvider() {
    _init();
  }

  Future<void> _init() async {
    _taskBox = await Hive.openBox<Task>('Tasks Box');
    _task = _taskBox.values.toList();
    sortTasks();
    notifyListeners();
  }

  void sortTasks() {
    _task.sort((a, b) {
      const priorityOrder = {"High": 1, "Medium": 2, "Low": 3};

      return priorityOrder[a.priority]!.compareTo(priorityOrder[b.priority]!);
    });
  }

  Future<void> addTask(Task task) async {
    await _taskBox.add(task);
    _task = _taskBox.values.toList();
    sortTasks();
    notifyListeners();
  }

  Future<void> saveTask(Task task) async {
    await task.save();
    _task = _taskBox.values.toList();
    sortTasks();
    notifyListeners();
  }

  Future<void> deleteTask(Task task) async {
    await task.delete();
    _task = _taskBox.values.toList();
    sortTasks();
    notifyListeners();
  }
}
