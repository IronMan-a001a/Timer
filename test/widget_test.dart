import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:provider/provider.dart';
import 'package:timer/models/timer_model.dart';
import 'package:timer/services/timer_service.dart';
import 'package:timer/screens/timer_screen.dart';

void main() {
  testWidgets('Timer app smoke test', (WidgetTester tester) async {
    await tester.pumpWidget(
      ChangeNotifierProvider(
        create: (_) => TimerService(),
        child: const MaterialApp(
          home: TimerScreen(),
        ),
      ),
    );

    expect(find.text('00:00:00'), findsOneWidget);
    expect(find.text('Start'), findsOneWidget);
  });

  group('TimerModel', () {
    test('initial state is correct', () {
      const timer = TimerModel();
      expect(timer.seconds, 0);
      expect(timer.isRunning, false);
    });

    test('formattedTime displays correctly', () {
      const timer = TimerModel(seconds: 3661);
      expect(timer.formattedTime, '01:01:01');
    });

    test('copyWith creates new instance', () {
      const timer = TimerModel(seconds: 100, isRunning: true);
      final newTimer = timer.copyWith(seconds: 200);
      expect(newTimer.seconds, 200);
      expect(newTimer.isRunning, true);
    });
  });

  group('TimerService', () {
    test('initial state', () {
      final service = TimerService();
      expect(service.seconds, 0);
      expect(service.isRunning, false);
    });
  });
}
