import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../providers/providers.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/stat_card.dart';
import '../widgets/weekly_chart.dart';

class StatsScreen extends ConsumerStatefulWidget {
  const StatsScreen({super.key});

  @override
  ConsumerState<StatsScreen> createState() => _StatsScreenState();
}

class _StatsScreenState extends ConsumerState<StatsScreen> {
  int _weeksBack = 0;

  @override
  Widget build(BuildContext context) {
    final habits = ref.watch(habitsProvider);
    final today = ref.watch(todayProvider);
    final monday = addDays(startOfWeek(today), -7 * _weeksBack);

    final data = <DayProgress>[];
    for (var i = 0; i < 7; i++) {
      final day = addDays(monday, i);
      final active = day.isAfter(today)
          ? 0
          : habits.where((h) => h.countsOn(day)).length;
      final done = habits.where((h) => h.isDoneOn(day)).length;
      data.add(DayProgress(day: day, done: done, total: active));
    }
    final done = data.fold<int>(0, (sum, d) => sum + d.done);
    final total = data.fold<int>(0, (sum, d) => sum + d.total);
    final percent = total == 0 ? 0 : (done / total * 100).round();
    final best = habits.fold<int>(
      0,
      (max, h) => h.bestStreak > max ? h.bestStreak : max,
    );
    final ranked = [...habits]..sort(
        (a, b) => b.currentStreak(today).compareTo(a.currentStreak(today)),
      );

    return Scaffold(
      appBar: AppBar(
        title: const Text(
          'Stats',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 16),
            decoration: BoxDecoration(
              color: context.card,
              borderRadius: BorderRadius.circular(20),
            ),
            child: Column(
              children: [
                Row(
                  children: [
                    IconButton(
                      tooltip: 'Previous week',
                      icon: const Icon(Icons.chevron_left),
                      onPressed: () => setState(() => _weeksBack++),
                    ),
                    Expanded(
                      child: Text(
                        _weeksBack == 0
                            ? 'This week'
                            : '${shortDate(monday)} – ${shortDate(addDays(monday, 6))}',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    IconButton(
                      tooltip: 'Next week',
                      icon: const Icon(Icons.chevron_right),
                      onPressed: _weeksBack == 0
                          ? null
                          : () => setState(() => _weeksBack--),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                WeeklyChart(data: data, today: today),
              ],
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: StatCard(label: 'Completion', value: '$percent%'),
              ),
              const SizedBox(width: 10),
              Expanded(child: StatCard(label: 'Check-offs', value: '$done')),
              const SizedBox(width: 10),
              Expanded(child: StatCard(label: 'Best streak', value: '$best')),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'Current streaks',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 8),
          if (ranked.isEmpty)
            Text(
              'Add a habit to see its streak here.',
              style: TextStyle(color: context.muted),
            ),
          for (final habit in ranked)
            ListTile(
              contentPadding: EdgeInsets.zero,
              leading: Text(habit.emoji, style: const TextStyle(fontSize: 24)),
              title: Text(habit.name),
              subtitle: Text(
                'Best: ${habit.bestStreak}',
                style: TextStyle(color: context.muted),
              ),
              trailing: Text(
                '🔥 ${habit.currentStreak(today)}',
                style: const TextStyle(
                  fontSize: 16,
                  fontWeight: FontWeight.bold,
                ),
              ),
            ),
        ],
      ),
    );
  }
}
