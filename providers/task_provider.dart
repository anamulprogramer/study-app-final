import 'package:flutter/material.dart';

import '../models/task.dart';
import '../services/task_repository.dart';

enum TaskFilter { all, pending, done }

class TaskProvider extends ChangeNotifier {
  TaskProvider(this._repo);
  final TaskRepository _repo;

  List<Task> _tasks = [];
  bool loading = false;
  String? error;
  TaskFilter filter = TaskFilter.all;
  String query = '';
  int todayMinutes = 0;

  List<Task> get visible => _tasks.where((t) {
        final okFilter = filter == TaskFilter.all ||
            (filter == TaskFilter.done ? t.isDone : !t.isDone);
        final q = query.trim().toLowerCase();
        final okQuery = q.isEmpty ||
            t.title.toLowerCase().contains(q) ||
            t.subject.toLowerCase().contains(q);
        return okFilter && okQuery;
      }).toList();

  List<Task> get all => List.unmodifiable(_tasks);

  List<Task> tasksOn(DateTime day) => _tasks
      .where((t) =>
          t.dueDate.year == day.year &&
          t.dueDate.month == day.month &&
          t.dueDate.day == day.day)
      .toList();

  int get total => _tasks.length;
  int get doneCount => _tasks.where((t) => t.isDone).length;
  int get overdueCount => _tasks.where((t) => t.isOverdue).length;
  double get progress => total == 0 ? 0 : doneCount / total;
  List<Task> get upcoming =>
      (_tasks.where((t) => !t.isDone).toList()..sort((a, b) => a.dueDate.compareTo(b.dueDate)))
          .take(5)
          .toList();

  Future<void> load() async {
    loading = true;
    error = null;
    notifyListeners();
    try {
      _tasks = await _repo.fetchTasks();
    } catch (_) {
      _tasks = _repo.cachedTasks();
      error = 'Offline or server error - showing cached tasks.';
    }
    await refreshMinutes(notify: false);
    loading = false;
    notifyListeners();
  }

  Future<void> refreshMinutes({bool notify = true}) async {
    try {
      final now = DateTime.now();
      todayMinutes = await _repo.minutesSince(DateTime(now.year, now.month, now.day));
    } catch (_) {/* keep last value */}
    if (notify) notifyListeners();
  }

  void _sort() => _tasks.sort((a, b) => a.dueDate.compareTo(b.dueDate));

  Future<bool> add(Task t) => _run(() async {
        _tasks = [..._tasks, await _repo.addTask(t)];
        _sort();
      });

  Future<bool> update(Task t) => _run(() async {
        final saved = await _repo.updateTask(t);
        _tasks = [for (final x in _tasks) x.id == saved.id ? saved : x];
        _sort();
      });

  Future<bool> toggle(Task t) => update(t.copyWith(isDone: !t.isDone));

  Future<bool> remove(String id) => _run(() async {
        await _repo.deleteTask(id);
        _tasks = _tasks.where((t) => t.id != id).toList();
      });

  void setFilter(TaskFilter f) {
    filter = f;
    notifyListeners();
  }

  void setQuery(String q) {
    query = q;
    notifyListeners();
  }

  void clear() {
    _tasks = [];
    todayMinutes = 0;
    error = null;
    notifyListeners();
  }

  Future<bool> _run(Future<void> Function() op) async {
    try {
      await op();
      error = null;
      await _repo.cacheTasks(_tasks);
      notifyListeners();
      return true;
    } catch (e) {
      error = 'Action failed: $e';
      notifyListeners();
      return false;
    }
  }
}
