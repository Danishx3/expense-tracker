import 'package:flutter/material.dart';
import '../models/debt.dart';
import '../db/database_helper.dart';

class DebtProvider with ChangeNotifier {
  List<DebtModel> _debts = [];
  List<DebtModel> get debts => _debts;

  double get totalBorrowed {
    return _debts
        .where((debt) => !debt.isOwedToMe && !debt.isSettled)
        .fold(0.0, (sum, debt) => sum + (debt.amount - debt.amountPaid));
  }

  double get totalLent {
    return _debts
        .where((debt) => debt.isOwedToMe && !debt.isSettled)
        .fold(0.0, (sum, debt) => sum + (debt.amount - debt.amountPaid));
  }

  Future<void> loadDebts() async {
    _debts = await DatabaseHelper.instance.getDebts();
    notifyListeners();
  }

  Future<void> addDebt(DebtModel debt) async {
    await DatabaseHelper.instance.insertDebt(debt);
    await loadDebts();
  }

  Future<void> updateDebt(DebtModel debt) async {
    await DatabaseHelper.instance.updateDebt(debt);
    await loadDebts();
  }

  Future<void> deleteDebt(String id) async {
    await DatabaseHelper.instance.deleteDebt(id);
    await loadDebts();
  }

  Future<void> toggleSettled(String id, bool currentStatus) async {
    final debt = _debts.firstWhere((d) => d.id == id);
    final updatedDebt = debt.copyWith(isSettled: !currentStatus);
    await DatabaseHelper.instance.updateDebt(updatedDebt);
    await loadDebts();
  }

  Future<void> addPartialPayment(String id, double payment, DateTime paymentDate) async {
    final debt = _debts.firstWhere((d) => d.id == id);
    final newAmountPaid = debt.amountPaid + payment;
    final isSettled = newAmountPaid >= debt.amount;
    
    final newPayment = {
      'amount': payment,
      'date': paymentDate.toIso8601String(),
    };
    final newHistory = List<Map<String, dynamic>>.from(debt.paymentHistory)..add(newPayment);

    final updatedDebt = debt.copyWith(
      amountPaid: newAmountPaid,
      isSettled: isSettled,
      paymentHistory: newHistory,
    );
    await DatabaseHelper.instance.updateDebt(updatedDebt);
    await loadDebts();
  }
}
