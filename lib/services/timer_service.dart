import 'dart:async';
import 'package:flutter/foundation.dart';
import '../models/timer_model.dart';

class TimerService extends ChangeNotifier {
  TimerModel _timer = const TimerModel();
  Timer? _timerInstance;

  TimerModel get timer => _timer;
  int get seconds => _timer.seconds;
  bool get isRunning => _timer.isRunning;
  String get formattedTime => _timer.formattedTime;

  void start() {
    if (_timer.isRunning) return;

    _timer = _timer.copyWith(isRunning: true);
    notifyListeners();

    _timerInstance = Timer.periodic(const Duration(seconds: 1), (_) {
      _timer = _timer.copyWith(seconds: _timer.seconds + 1);
      notifyListeners();
    });
  }

  void pause() {
    _timerInstance?.cancel();
    _timer = _timer.copyWith(isRunning: false);
    notifyListeners();
  }

  void reset() {
    _timerInstance?.cancel();
    _timer = const TimerModel();
    notifyListeners();
  }

  void toggle() {
    if (_timer.isRunning) {
      pause();
    } else {
      start();
    }
  }

  @override
  void dispose() {
    _timerInstance?.cancel();
    super.dispose();
  }
}
