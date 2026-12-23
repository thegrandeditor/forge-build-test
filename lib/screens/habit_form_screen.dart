import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../models/habit.dart';
import '../providers/providers.dart';
import '../theme.dart';

const List<String> _emojis = [
  '💧',
  '🏃',
  '📚',
  '🧘',
  '💪',
  '🥗',
  '😴',
  '✍️',
  '🎸',
  '🧹',
  '💊',
  '🌱',
  '🚶',
  '🧠',
  '💰',
  '⭐',
];

class HabitFormScreen extends ConsumerStatefulWidget {
  const HabitFormScreen({super.key, this.habit});

  /// The habit to edit, or null to create a new one.
  final Habit? habit;

  @override
  ConsumerState<HabitFormScreen> createState() => _HabitFormScreenState();
}

class _HabitFormScreenState extends ConsumerState<HabitFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _name;
  late String _emoji;
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _name = TextEditingController(text: widget.habit?.name ?? '');
    _emoji = widget.habit?.emoji ?? _emojis.first;
  }

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  String? _validateName(String? value) {
    final name = (value ?? '').trim();
    if (name.isEmpty) return 'Enter a name for your habit';
    if (name.length < 2) return 'Use at least 2 characters';
    final duplicate = ref.read(habitsProvider).any(
          (h) =>
              h.id != widget.habit?.id &&
              h.name.toLowerCase() == name.toLowerCase(),
        );
    return duplicate ? 'You already have a habit with this name' : null;
  }

  Future<void> _save() async {
    if (_saving || !_formKey.currentState!.validate()) return;
    setState(() => _saving = true);
    final notifier = ref.read(habitsProvider.notifier);
    final name = _name.text.trim();
    final habit = widget.habit;
    if (habit == null) {
      await notifier.add(name, _emoji);
    } else {
      await notifier.edit(habit.id, name, _emoji);
    }
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(widget.habit == null ? 'New habit' : 'Edit habit'),
      ),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(16),
            children: [
              TextFormField(
                controller: _name,
                autofocus: widget.habit == null,
                maxLength: 40,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.done,
                decoration: const InputDecoration(
                  labelText: 'Habit name',
                  hintText: 'e.g. Drink water',
                ),
                validator: _validateName,
                onFieldSubmitted: (_) => _save(),
              ),
              const SizedBox(height: 16),
              const Text(
                'Choose an icon',
                style: TextStyle(fontWeight: FontWeight.w600),
              ),
              const SizedBox(height: 12),
              Wrap(
                spacing: 10,
                runSpacing: 10,
                children: [
                  for (final emoji in _emojis)
                    InkWell(
                      borderRadius: BorderRadius.circular(14),
                      onTap: () => setState(() => _emoji = emoji),
                      child: Container(
                        width: 56,
                        height: 56,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: _emoji == emoji
                              ? context.accent.withAlpha(45)
                              : context.card,
                          borderRadius: BorderRadius.circular(14),
                          border: Border.all(
                            width: 2,
                            color: _emoji == emoji
                                ? context.accent
                                : Colors.transparent,
                          ),
                        ),
                        child:
                            Text(emoji, style: const TextStyle(fontSize: 26)),
                      ),
                    ),
                ],
              ),
              const SizedBox(height: 32),
              FilledButton(
                onPressed: _saving ? null : _save,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(52),
                ),
                child: Text(
                  widget.habit == null ? 'Create habit' : 'Save changes',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
