import 'dart:async';

import 'package:flutter/material.dart';

import '../services/task_repository.dart';
import 'settings_provider.dart';

/// Pomodoro timer. A completed focus phase is stored in study_sessions.
class TimerProvider extends ChangeNotifier {
  TimerProvider(this._repo, this._settings, {this.onSessionSaved});
  final TaskRepository _repo;
  final SettingsProvider _settings;
  final VoidCallback? onSessionSaved;

  Timer? _ticker;
  bool focusPhase = true;
  bool running = false;
  int? _remaining; // null = idle, show configured duration
  String? taskId;
  String? error;

  int get phaseSeconds =>
      (focusPhase ? _settings.focusMinutes : _settings.breakMinutes) * 60;
  int get remaining => _remaining ?? phaseSeconds;
  double get fraction => 1 - remaining / phaseSeconds;

  void selectTask(String? id) {
    taskId = id;
    notifyListeners();
  }

  void start() {
    if (running) return;
    _remaining ??= phaseSeconds;
    running = true;
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) => _tick());
    notifyListeners();
  }

  void pause() {
    _ticker?.cancel();
    running = false;
    notifyListeners();
  }

  void reset() {
    _ticker?.cancel();
    running = false;
    _remaining = null;
    notifyListeners();
  }

  void _tick() {
    final r = (_remaining ?? 0) - 1;
    if (r <= 0) {
      _complete();
    } else {
      _remaining = r;
      notifyListeners();
    }
  }

  Future<void> _complete() async {
    _ticker?.cancel();
    running = false;
    _remaining = null;
    final wasFocus = focusPhase;
    final minutes = _settings.focusMinutes;
    focusPhase = !focusPhase;
    notifyListeners();
    if (wasFocus) {
      try {
        await _repo.addSession(minutes, taskId: taskId);
        error = null;
        onSessionSaved?.call();
      } catch (e) {
        error = 'Could not save session: $e';
      }
      notifyListeners();
    }
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
