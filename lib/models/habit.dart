import '../utils/dates.dart';

class Habit {
  const Habit({
    required this.id,
    required this.name,
    required this.emoji,
    required this.createdAt,
    this.completions = const {},
  });

  factory Habit.fromJson(Map<String, dynamic> json) => Habit(
        id: json['id'] as String,
        name: json['name'] as String,
        emoji: json['emoji'] as String,
        createdAt: DateTime.parse(json['createdAt'] as String),
        completions:
            (json['completions'] as List<dynamic>).cast<String>().toSet(),
      );

  final String id;
  final String name;
  final String emoji;
  final DateTime createdAt;

  /// Completed days, stored as yyyy-MM-dd keys.
  final Set<String> completions;

  Map<String, dynamic> toJson() => {
        'id': id,
        'name': name,
        'emoji': emoji,
        'createdAt': createdAt.toIso8601String(),
        'completions': completions.toList()..sort(),
      };

  Habit copyWith({String? name, String? emoji, Set<String>? completions}) =>
      Habit(
        id: id,
        name: name ?? this.name,
        emoji: emoji ?? this.emoji,
        createdAt: createdAt,
        completions: completions ?? this.completions,
      );

  bool isDoneOn(DateTime day) => completions.contains(dateKey(day));

  /// Whether this habit should count towards the totals of [day].
  bool countsOn(DateTime day) =>
      !dateOnly(createdAt).isAfter(dateOnly(day)) || isDoneOn(day);

  /// An unfinished today does not break the streak until the day is over.
  int currentStreak(DateTime today) {
    var cursor = isDoneOn(today) ? dateOnly(today) : addDays(today, -1);
    var count = 0;
    while (isDoneOn(cursor)) {
      count++;
      cursor = addDays(cursor, -1);
    }
    return count;
  }

  int get bestStreak {
    final days = completions.map(DateTime.parse).toList()..sort();
    var best = 0;
    var run = 0;
    DateTime? previous;
    for (final day in days) {
      final consecutive = previous != null && addDays(previous, 1) == day;
      run = consecutive ? run + 1 : 1;
      if (run > best) best = run;
      previous = day;
    }
    return best;
  }
}
