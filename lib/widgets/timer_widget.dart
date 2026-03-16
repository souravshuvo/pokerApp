import 'package:flutter/material.dart';
import '../utils/app_theme.dart';

class TimerWidget extends StatelessWidget {
  final int timeLeft;

  const TimerWidget({super.key, required this.timeLeft});

  @override
  Widget build(BuildContext context) {
    final fraction = timeLeft / 30.0;
    final color = fraction > 0.5
        ? AppTheme.primaryGreen
        : fraction > 0.25
            ? Colors.orange
            : Colors.red;

    return SizedBox(
      width: 48,
      height: 48,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CircularProgressIndicator(
            value: fraction,
            color: color,
            backgroundColor: Colors.white12,
            strokeWidth: 4,
          ),
          Text(
            '$timeLeft',
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.bold,
              fontSize: 14,
            ),
          ),
        ],
      ),
    );
  }
}
