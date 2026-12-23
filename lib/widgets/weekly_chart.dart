import 'package:flutter/material.dart';

import '../theme.dart';
import '../utils/dates.dart';

class DayProgress {
  const DayProgress({
    required this.day,
    required this.done,
    required this.total,
  });

  final DateTime day;
  final int done;
  final int total;

  double get ratio => total == 0 ? 0 : (done / total).clamp(0.0, 1.0);
}

class WeeklyChart extends StatelessWidget {
  const WeeklyChart({super.key, required this.data, required this.today});

  final List<DayProgress> data;
  final DateTime today;

  static const double _barHeight = 150;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        for (final item in data)
          Expanded(
            child: Semantics(
              label:
                  '${longDate(item.day)}: ${item.done} of ${item.total} completed',
              excludeSemantics: true,
              child: Column(
                children: [
                  Text(
                    item.total == 0 ? '–' : '${item.done}/${item.total}',
                    style: TextStyle(fontSize: 12, color: context.muted),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    width: 24,
                    height: _barHeight,
                    alignment: Alignment.bottomCenter,
                    decoration: BoxDecoration(
                      color: context.track,
                      borderRadius: BorderRadius.circular(8),
                    ),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 350),
                      curve: Curves.easeOut,
                      width: 24,
                      height: _barHeight * item.ratio,
                      decoration: BoxDecoration(
                        color: context.accent,
                        borderRadius: BorderRadius.circular(8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    kWeekdays[item.day.weekday - 1],
                    style: TextStyle(
                      fontSize: 12,
                      color: item.day == today ? context.accent : context.muted,
                      fontWeight: item.day == today
                          ? FontWeight.bold
                          : FontWeight.normal,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}
