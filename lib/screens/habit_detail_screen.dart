import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/habit.dart';
import '../providers/providers.dart';
import '../theme.dart';
import '../utils/dates.dart';
import '../widgets/stat_card.dart';
import 'habit_form_screen.dart';

class HabitDetailScreen extends ConsumerWidget {
  const HabitDetailScreen({super.key, required this.habitId});

  final String habitId;

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    Habit habit,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete habit?'),
        content: Text(
          '${habit.name} and all of its history will be permanently deleted.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text('Delete'),
          ),
        ],
      ),
    );
    if (confirmed != true || !context.mounted) return;
    final notifier = ref.read(habitsProvider.notifier);
    Navigator.of(context).pop();
    await notifier.remove(habit.id);
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final matches = ref.watch(habitsProvider).where((h) => h.id == habitId);
    if (matches.isEmpty) return const Scaffold(body: SizedBox.shrink());
    final habit = matches.first;
    final today = ref.watch(todayProvider);
    final days = [for (var i = 27; i >= 0; i--) addDays(today, -i)];

    return Scaffold(
      appBar: AppBar(
        title: Text('${habit.emoji}  ${habit.name}'),
        actions: [
          IconButton(
            tooltip: 'Edit',
            icon: const Icon(Icons.edit_outlined),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => HabitFormScreen(habit: habit),
              ),
            ),
          ),
          IconButton(
            tooltip: 'Delete',
            icon: const Icon(Icons.delete_outline),
            onPressed: () => _confirmDelete(context, ref, habit),
          ),
        ],
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          Row(
            children: [
              Expanded(
                child: StatCard(
                  label: 'Current streak',
                  value: '${habit.currentStreak(today)}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Best streak',
                  value: '${habit.bestStreak}',
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: StatCard(
                  label: 'Total days',
                  value: '${habit.completions.length}',
                ),
              ),
            ],
          ),
          const SizedBox(height: 28),
          const Text(
            'Last 28 days',
            style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 4),
          Text(
            'Tap a day to change it.',
            style: TextStyle(color: context.muted),
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              for (final day in days.take(7))
                Expanded(
                  child: Text(
                    kWeekdays[day.weekday - 1],
                    textAlign: TextAlign.center,
                    style: TextStyle(fontSize: 12, color: context.muted),
                  ),
                ),
            ],
          ),
          const SizedBox(height: 8),
          GridView.count(
            crossAxisCount: 7,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 6,
            crossAxisSpacing: 6,
            children: [
              for (final day in days)
                _DayCell(
                  day: day,
                  done: habit.isDoneOn(day),
                  isToday: day == today,
                  onTap: () =>
                      ref.read(habitsProvider.notifier).toggle(habit.id, day),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    required this.day,
    required this.done,
    required this.isToday,
    required this.onTap,
  });

  final DateTime day;
  final bool done;
  final bool isToday;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Semantics(
      button: true,
      label: '${longDate(day)}, ${done ? 'done' : 'not done'}',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        borderRadius: BorderRadius.circular(10),
        onTap: onTap,
        child: Container(
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: done ? context.accent : context.card,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              width: 2,
              color: isToday ? context.accent : Colors.transparent,
            ),
          ),
          child: Text(
            '${day.day}',
            style: TextStyle(
              fontWeight: FontWeight.w600,
              color: done ? context.onAccent : context.textColor,
            ),
          ),
        ),
      ),
    );
  }
}
