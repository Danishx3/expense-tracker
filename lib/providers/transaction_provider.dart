import 'package:flutter/material.dart';
import '../models/transaction.dart';
import '../db/database_helper.dart';

class TransactionProvider with ChangeNotifier {
  List<TransactionModel> _transactions = [];
  DateTime? _filterStartDate;
  DateTime? _filterEndDate;

  List<TransactionModel> get transactions => _transactions;
  DateTime? get filterStartDate => _filterStartDate;
  DateTime? get filterEndDate => _filterEndDate;

  TransactionProvider() {
    loadTransactions();
  }

  Future<void> loadTransactions() async {
    _transactions = await DatabaseHelper.instance.getTransactions(
      startDate: _filterStartDate,
      endDate: _filterEndDate,
    );
    notifyListeners();
  }

  Future<void> addTransaction(TransactionModel transaction) async {
    await DatabaseHelper.instance.insertTransaction(transaction);
    await loadTransactions();
  }

  Future<void> deleteTransaction(String id) async {
    await DatabaseHelper.instance.deleteTransaction(id);
    await loadTransactions();
  }

  void setDateFilter(DateTime? start, DateTime? end) {
    _filterStartDate = start;
    if (end != null) {
      // Include the entire end day
      _filterEndDate = DateTime(end.year, end.month, end.day, 23, 59, 59);
    } else {
      _filterEndDate = null;
    }
    loadTransactions();
  }

  void clearDateFilter() {
    _filterStartDate = null;
    _filterEndDate = null;
    loadTransactions();
  }

  double get totalIncome {
    return _transactions
        .where((t) => !t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get totalExpense {
    return _transactions
        .where((t) => t.isExpense)
        .fold(0.0, (sum, t) => sum + t.amount);
  }

  double get balance {
    return totalIncome - totalExpense;
  }

  double get averageExpense {
    final expenses = _transactions.where((t) => t.isExpense).toList();
    if (expenses.isEmpty) return 0.0;

    // Calculate unique days with an expense
    final uniqueDays = expenses.map((e) => DateTime(e.date.year, e.date.month, e.date.day)).toSet();
    
    if (uniqueDays.isEmpty) return 0.0;
    
    return totalExpense / uniqueDays.length;
  }
}
