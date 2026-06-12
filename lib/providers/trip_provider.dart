import 'package:flutter/material.dart';
import '../models/trip.dart';
import '../models/trip_member.dart';
import '../models/trip_expense.dart';
import '../db/database_helper.dart';

class TripProvider with ChangeNotifier {
  List<TripModel> _trips = [];
  List<TripModel> get trips => _trips;

  // Selected trip data
  List<TripMemberModel> _currentTripMembers = [];
  List<TripMemberModel> get currentTripMembers => _currentTripMembers;

  List<TripExpenseModel> _currentTripExpenses = [];
  List<TripExpenseModel> get currentTripExpenses => _currentTripExpenses;

  Future<void> loadTrips() async {
    _trips = await DatabaseHelper.instance.getTrips();
    notifyListeners();
  }

  Future<void> addTrip(String name) async {
    final newTrip = TripModel(name: name, date: DateTime.now());
    await DatabaseHelper.instance.insertTrip(newTrip);
    await loadTrips();
  }

  Future<void> updateTrip(TripModel trip) async {
    await DatabaseHelper.instance.updateTrip(trip);
    await loadTrips();
  }

  Future<void> deleteTrip(String tripId) async {
    await DatabaseHelper.instance.deleteTrip(tripId);
    await loadTrips();
  }

  Future<void> loadTripDetails(String tripId) async {
    _currentTripMembers = await DatabaseHelper.instance.getTripMembers(tripId);
    _currentTripExpenses = await DatabaseHelper.instance.getTripExpenses(tripId);
    notifyListeners();
  }

  Future<void> addTripMember(String tripId, String name) async {
    final newMember = TripMemberModel(tripId: tripId, name: name);
    await DatabaseHelper.instance.insertTripMember(newMember);
    await loadTripDetails(tripId);
  }

  Future<void> updateTripMemberName(String memberId, String newName, String tripId) async {
    await DatabaseHelper.instance.updateTripMemberName(memberId, newName);
    await loadTripDetails(tripId);
  }

  Future<void> deleteTripMember(String memberId, String tripId) async {
    await DatabaseHelper.instance.deleteTripMember(memberId);
    await loadTripDetails(tripId);
  }

  Future<void> addTripExpense(String tripId, String memberId, double amount, String description) async {
    final newExpense = TripExpenseModel(
      tripId: tripId,
      memberId: memberId,
      amount: amount,
      description: description,
      date: DateTime.now(),
    );
    await DatabaseHelper.instance.insertTripExpense(newExpense);
    await loadTripDetails(tripId);
  }

  Future<void> markMemberSettled(String memberId, bool isSettled, String tripId) async {
    await DatabaseHelper.instance.updateTripMemberSettledStatus(memberId, isSettled);
    await loadTripDetails(tripId);
  }

  Future<void> updateTripExpense(TripExpenseModel updatedExpense) async {
    await DatabaseHelper.instance.updateTripExpense(updatedExpense);
    await loadTripDetails(updatedExpense.tripId);
  }

  Future<void> deleteTripExpense(String expenseId, String tripId) async {
    await DatabaseHelper.instance.deleteTripExpense(expenseId);
    await loadTripDetails(tripId);
  }

  // --- Calculations ---

  double getTotalExpense() {
    return _currentTripExpenses.fold(0, (sum, expense) => sum + expense.amount);
  }

  double getPerHeadExpense() {
    if (_currentTripMembers.isEmpty) return 0;
    return getTotalExpense() / _currentTripMembers.length;
  }

  double getMemberTotalSpent(String memberId) {
    return _currentTripExpenses
        .where((e) => e.memberId == memberId)
        .fold(0, (sum, expense) => sum + expense.amount);
  }

  double getMemberBalance(String memberId) {
    // Balance = Amount Spent - Per Head Expense
    // Positive means they are owed money, negative means they owe money.
    return getMemberTotalSpent(memberId) - getPerHeadExpense();
  }
}
