import 'package:flutter/cupertino.dart';
import 'package:provider/provider.dart';
import '../services/timer_service.dart';
import '../services/auth_service.dart';
import '../widgets/timer_display.dart';
import 'login_screen.dart';

class TimerScreen extends StatelessWidget {
  const TimerScreen({super.key});

  Future<void> _handleLogout(BuildContext context) async {
    await AuthService.logout();
    if (context.mounted) {
      Navigator.of(context).pushAndRemoveUntil(
        CupertinoPageRoute(builder: (_) => const LoginScreen()),
        (route) => false,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return CupertinoPageScaffold(
      navigationBar: CupertinoNavigationBar(
        middle: const Text('Timer'),
        trailing: CupertinoButton(
          padding: EdgeInsets.zero,
          child: const Icon(CupertinoIcons.square_arrow_right),
          onPressed: () => _handleLogout(context),
        ),
      ),
      child: SafeArea(
        child: Consumer<TimerService>(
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
                      CupertinoButton.filled(
                        onPressed: timerService.toggle,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              timerService.isRunning
                                  ? CupertinoIcons.pause_fill
                                  : CupertinoIcons.play_fill,
                            ),
                            const SizedBox(width: 8),
                            Text(timerService.isRunning ? 'Pause' : 'Start'),
                          ],
                        ),
                      ),
                      const SizedBox(width: 16),
                      CupertinoButton(
                        onPressed: timerService.reset,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: const [
                            Icon(CupertinoIcons.refresh),
                            SizedBox(width: 8),
                            Text('Reset'),
                          ],
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            );
          },
        ),
      ),
    );
  }
}
