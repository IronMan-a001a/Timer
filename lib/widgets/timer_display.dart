import 'package:flutter/cupertino.dart';

class TimerDisplay extends StatelessWidget {
  final String formattedTime;

  const TimerDisplay({
    super.key,
    required this.formattedTime,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(32),
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: CupertinoColors.systemGrey6,
        boxShadow: [
          BoxShadow(
            color: CupertinoColors.systemGrey.withOpacity(0.3),
            blurRadius: 20,
            offset: const Offset(0, 10),
          ),
        ],
      ),
      child: Text(
        formattedTime,
        style: const TextStyle(
          fontSize: 56,
          fontWeight: FontWeight.bold,
          fontFamily: 'SF Mono',
          letterSpacing: 2,
        ),
      ),
    );
  }
}
