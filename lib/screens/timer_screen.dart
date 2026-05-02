import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../services/timer_service.dart';
import '../services/auth_service.dart';
import '../widgets/timer_display.dart';
import '../widgets/timer_control_button.dart';
import 'login_screen.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    await AuthService.logout();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Timer'),
        centerTitle: true,
        actions: [
          IconButton(
            icon: const Icon(Icons.logout),
            onPressed: () => _handleLogout(context),
            tooltip: 'Logout',
          ),
        ],
      ),
      body: Consumer<TimerService>(
        builder: (context, timerService, child) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                TimerDisplay(
                  formattedTime: timerService.formattedTime,
                ),
                const SizedBox(height: 48),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    TimerControlButton(
                      icon: timerService.isRunning
                          ? Icons.pause
                          : Icons.play_arrow,
                      label: timerService.isRunning ? 'Pause' : 'Start',
                      onPressed: timerService.toggle,
                      isPrimary: true,
                    ),
                    const SizedBox(width: 16),
                    TimerControlButton(
                      icon: Icons.refresh,
                      label: 'Reset',
                      onPressed: timerService.reset,
                    ),
                  ],
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
