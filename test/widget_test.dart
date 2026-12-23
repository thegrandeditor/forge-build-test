import 'package:flutter_test/flutter_test.dart';
import 'package:habit_tracker/models/habit.dart';

Habit _habit(Set<String> completions) => Habit(
      id: '1',
      name: 'Read',
      emoji: '📚',
      createdAt: DateTime(2024, 1, 1),
      completions: completions,
    );

void main() {
  final today = DateTime(2024, 3, 1);

  test('current streak crosses a leap-year month boundary', () {
    final habit = _habit({'2024-02-28', '2024-02-29', '2024-03-01'});
    expect(habit.currentStreak(today), 3);
  });

  test('an unfinished today keeps the streak from yesterday', () {
    expect(_habit({'2024-02-28', '2024-02-29'}).currentStreak(today), 2);
  });

  test('a missed day resets the current streak but not the best', () {
    final habit = _habit({'2024-02-25', '2024-02-26', '2024-02-27'});
    expect(habit.currentStreak(today), 0);
    expect(habit.bestStreak, 3);
  });

  test('habit survives a JSON round trip', () {
    final habit = _habit({'2024-03-01'});
    final restored = Habit.fromJson(habit.toJson());
    expect(restored.name, habit.name);
    expect(restored.createdAt, habit.createdAt);
    expect(restored.completions, habit.completions);
  });
}
