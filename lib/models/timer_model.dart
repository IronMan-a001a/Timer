class TimerModel {
  final int seconds;
  final bool isRunning;

  const TimerModel({
    this.seconds = 0,
    this.isRunning = false,
  });

  String get formattedTime {
    int hours = seconds ~/ 3600;
    int minutes = (seconds % 3600) ~/ 60;
    int secs = seconds % 60;
    return '${hours.toString().padLeft(2, '0')}:'
        '${minutes.toString().padLeft(2, '0')}:'
        '${secs.toString().padLeft(2, '0')}';
  }

  int get hours => seconds ~/ 3600;
  int get minutes => (seconds % 3600) ~/ 60;
  int get secs => seconds % 60;

  TimerModel copyWith({
    int? seconds,
    bool? isRunning,
  }) {
    return TimerModel(
      seconds: seconds ?? this.seconds,
      isRunning: isRunning ?? this.isRunning,
    );
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is TimerModel &&
        other.seconds == seconds &&
        other.isRunning == isRunning;
  }

  @override
  int get hashCode => seconds.hashCode ^ isRunning.hashCode;

  @override
  String toString() => 'TimerModel(seconds: $seconds, isRunning: $isRunning)';
}
