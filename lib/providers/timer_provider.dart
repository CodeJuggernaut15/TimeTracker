import 'dart:async';

import 'package:flutter/foundation.dart';

import '../models/task.dart';

enum TimerStatus { idle, running, paused, completed, abandoned }

/// Drives a single focus session: a 1-second countdown with a small
/// state machine (idle → running ⇄ paused → completed/abandoned).
class TimerProvider extends ChangeNotifier {
  Timer? _ticker;

  TimerStatus _status = TimerStatus.idle;
  TimerStatus get status => _status;

  Task? _task;
  Task? get task => _task;

  int _totalSeconds = 0;
  int _remainingSeconds = 0;

  int get totalSeconds => _totalSeconds;
  int get remainingSeconds => _remainingSeconds;
  int get elapsedSeconds => _totalSeconds - _remainingSeconds;

  /// 0.0 → 1.0 fraction of the session elapsed.
  double get progress =>
      _totalSeconds == 0 ? 0 : elapsedSeconds / _totalSeconds;

  /// Whole minutes focused so far (rounded down).
  int get elapsedMinutes => elapsedSeconds ~/ 60;

  bool get isRunning => _status == TimerStatus.running;
  bool get isPaused => _status == TimerStatus.paused;

  void start(Task task) {
    _task = task;
    _totalSeconds = task.durationMinutes * 60;
    _remainingSeconds = _totalSeconds;
    _status = TimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(const Duration(seconds: 1), (_) {
      if (_remainingSeconds <= 1) {
        _remainingSeconds = 0;
        _ticker?.cancel();
        _status = TimerStatus.completed;
        notifyListeners();
      } else {
        _remainingSeconds--;
        notifyListeners();
      }
    });
  }

  void pause() {
    if (_status != TimerStatus.running) return;
    _ticker?.cancel();
    _status = TimerStatus.paused;
    notifyListeners();
  }

  void resume() {
    if (_status != TimerStatus.paused) return;
    _status = TimerStatus.running;
    _startTicker();
    notifyListeners();
  }

  /// User gave up before the timer finished.
  void abandon() {
    _ticker?.cancel();
    _status = TimerStatus.abandoned;
    notifyListeners();
  }

  /// Reset back to idle so the provider can be reused for another session.
  void reset() {
    _ticker?.cancel();
    _status = TimerStatus.idle;
    _task = null;
    _totalSeconds = 0;
    _remainingSeconds = 0;
    notifyListeners();
  }

  @override
  void dispose() {
    _ticker?.cancel();
    super.dispose();
  }
}
