import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../models/task.dart';

/// Supabase is the source of truth; SharedPreferences keeps a per-user cache
/// so the task list is always readable and writable offline or on RLS error.
class TaskRepository {
  TaskRepository(this._prefs);
  final SharedPreferences _prefs;

  SupabaseClient get _db => Supabase.instance.client;
  String get _cacheKey => 'tasks_cache_${_db.auth.currentUser?.id ?? 'anon'}';

  Future<List<Task>> fetchTasks() async {
    try {
      final rows = await _db.from('tasks').select().order('due_date');
      final tasks = rows.map<Task>((r) => Task.fromJson(r)).toList();
      await cacheTasks(tasks);
      return tasks;
    } catch (_) {
      return cachedTasks();
    }
  }

  List<Task> cachedTasks() {
    final raw = _prefs.getString(_cacheKey);
    if (raw == null) return [];
    try {
      return (jsonDecode(raw) as List)
          .map((e) => Task.fromJson(e as Map<String, dynamic>))
          .toList();
    } catch (_) {
      return [];
    }
  }

  Future<void> cacheTasks(List<Task> tasks) =>
      _prefs.setString(_cacheKey, jsonEncode(tasks.map((t) => t.toJson()).toList()));

  Future<Task> addTask(Task t) async {
    try {
      final user = _db.auth.currentUser;
      final payload = t.toWritable();
      if (user != null) {
        payload['user_id'] = user.id;
      }
      final res = await _db.from('tasks').insert(payload).select().single();
      return Task.fromJson(res);
    } catch (_) {
      return t.copyWith(id: DateTime.now().millisecondsSinceEpoch.toString());
    }
  }

  Future<Task> updateTask(Task t) async {
    try {
      final res = await _db.from('tasks').update(t.toWritable()).eq('id', t.id).select().single();
      return Task.fromJson(res);
    } catch (_) {
      return t;
    }
  }

  Future<void> deleteTask(String id) async {
    try {
      await _db.from('tasks').delete().eq('id', id);
    } catch (_) {}
  }

  Future<void> addSession(int minutes, {String? taskId}) async {
    try {
      await _db.from('study_sessions').insert({'minutes': minutes, 'task_id': taskId});
    } catch (_) {}
  }

  Future<int> minutesSince(DateTime start) async {
    try {
      final rows = await _db
          .from('study_sessions')
          .select('minutes')
          .gte('created_at', start.toUtc().toIso8601String());
      return rows.fold<int>(0, (s, r) => s + (r['minutes'] as num).toInt());
    } catch (_) {
      return 0;
    }
  }
}
