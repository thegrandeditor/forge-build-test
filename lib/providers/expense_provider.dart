import 'dart:convert';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/expense.dart';

final expenseProvider = StateNotifierProvider<ExpenseNotifier, List<Expense>>((ref) {
  return ExpenseNotifier();
});

class ExpenseNotifier extends StateNotifier<List<Expense>> {
  ExpenseNotifier() : super([]) {
    _loadExpenses();
  }

  static const _storageKey = 'spendlog_expenses';

  Future<void> _loadExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String? data = prefs.getString(_storageKey);
      if (data != null) {
        final List<dynamic> decoded = json.decode(data);
        state = decoded.map((item) => Expense.fromMap(item)).toList();
      }
    } catch (e) {
      // Fallback for web or storage errors
      state = [];
    }
  }

  Future<void> _saveExpenses() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final String encoded = json.encode(state.map((e) => e.toMap()).toList());
      await prefs.setString(_storageKey, encoded);
    } catch (e) {
      // Handle error
    }
  }

  void addExpense(Expense expense) {
    state = [expense, ...state];
    _saveExpenses();
  }

  void removeExpense(String id) {
    state = state.where((e) => e.id != id).toList();
    _saveExpenses();
  }

  double get totalSpending => state.fold(0, (sum, item) => sum + item.amount);

  List<Expense> get todayExpenses {
    final now = DateTime.now();
    return state.where((e) => 
      e.date.year == now.year && 
      e.date.month == now.month && 
      e.date.day == now.day
    ).toList();
  }

  List<Expense> get monthlyExpenses {
    final now = DateTime.now();
    return state.where((e) => 
      e.date.year == now.year && 
      e.date.month == now.month
    ).toList();
  }
}
