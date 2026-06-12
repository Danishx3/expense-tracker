import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/trip_provider.dart';
import '../models/trip_expense.dart';
import '../models/trip.dart';
import '../utils/pdf_helper.dart';

class TripDetailScreen extends StatefulWidget {
  final String tripId;
  final String tripName;

  const TripDetailScreen({Key? key, required this.tripId, required this.tripName}) : super(key: key);

  @override
  State<TripDetailScreen> createState() => _TripDetailScreenState();
}

class _TripDetailScreenState extends State<TripDetailScreen> {
  late String _currentTripName;

  @override
  void initState() {
    super.initState();
    _currentTripName = widget.tripName;
    Future.microtask(() =>
        Provider.of<TripProvider>(context, listen: false).loadTripDetails(widget.tripId));
  }

  void _showEditTripDialog() {
    final titleController = TextEditingController(text: _currentTripName);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Trip Name'),
          content: TextField(
            controller: titleController,
            decoration: const InputDecoration(hintText: 'Trip Name'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () async {
                if (titleController.text.isNotEmpty) {
                  final newName = titleController.text;
                  // Get the trip to update
                  final provider = Provider.of<TripProvider>(context, listen: false);
                  final tripToUpdate = provider.trips.firstWhere(
                    (t) => t.id == widget.tripId,
                    orElse: () => TripModel(id: widget.tripId, name: newName, date: DateTime.now()),
                  );
                  final updatedTrip = tripToUpdate.copyWith(name: newName);
                  await provider.updateTrip(updatedTrip);
                  
                  setState(() {
                    _currentTripName = newName;
                  });
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddMemberDialog() {
    final nameController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Add Member'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'Member Name'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Provider.of<TripProvider>(context, listen: false)
                      .addTripMember(widget.tripId, nameController.text);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditMemberDialog(var member) {
    final nameController = TextEditingController(text: member.name);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Member Name'),
          content: TextField(
            controller: nameController,
            decoration: const InputDecoration(hintText: 'Member Name'),
            autofocus: true,
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                if (nameController.text.isNotEmpty) {
                  Provider.of<TripProvider>(context, listen: false)
                      .updateTripMemberName(member.id!, nameController.text, widget.tripId);
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  void _showAddExpenseDialog(String memberId, String memberName) {
    final amountController = TextEditingController();
    final descriptionController = TextEditingController();

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: Text('Add Expense for $memberName'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                decoration: const InputDecoration(hintText: 'Amount', prefixText: '₹ '),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(hintText: 'Description'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0.0;
                final description = descriptionController.text;
                if (amount > 0 && description.isNotEmpty) {
                  Provider.of<TripProvider>(context, listen: false)
                      .addTripExpense(widget.tripId, memberId, amount, description);
                  Navigator.pop(context);
                }
              },
              child: const Text('Add'),
            ),
          ],
        );
      },
    );
  }

  void _showEditExpenseDialog(TripExpenseModel expense) {
    final amountController = TextEditingController(text: expense.amount.toString());
    final descriptionController = TextEditingController(text: expense.description);

    showDialog(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Edit Expense'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: amountController,
                decoration: const InputDecoration(hintText: 'Amount', prefixText: '₹ '),
                keyboardType: const TextInputType.numberWithOptions(decimal: true),
                autofocus: true,
              ),
              const SizedBox(height: 10),
              TextField(
                controller: descriptionController,
                decoration: const InputDecoration(hintText: 'Description'),
              ),
            ],
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancel'),
            ),
            ElevatedButton(
              onPressed: () {
                final amount = double.tryParse(amountController.text) ?? 0.0;
                final description = descriptionController.text;
                if (amount > 0 && description.isNotEmpty) {
                  final updatedExpense = expense.copyWith(
                    amount: amount,
                    description: description,
                  );
                  Provider.of<TripProvider>(context, listen: false)
                      .updateTripExpense(updatedExpense);
                  Navigator.pop(context);
                }
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: Text(_currentTripName, style: const TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.edit),
            tooltip: 'Edit Trip Name',
            onPressed: _showEditTripDialog,
          ),
          IconButton(
            icon: const Icon(Icons.print),
            tooltip: 'Print Trip Details',
            onPressed: () {
              final tripProvider = Provider.of<TripProvider>(context, listen: false);
              
              final memberSpends = <String, double>{};
              final memberBalances = <String, double>{};
              
              for (var member in tripProvider.currentTripMembers) {
                if (member.id != null) {
                  memberSpends[member.id!] = tripProvider.getMemberTotalSpent(member.id!);
                  memberBalances[member.id!] = tripProvider.getMemberBalance(member.id!);
                }
              }
              
              PdfHelper.printTripDetails(
                trip: TripModel(id: widget.tripId, name: widget.tripName, date: DateTime.now()),
                members: tripProvider.currentTripMembers,
                expenses: tripProvider.currentTripExpenses,
                totalExpense: tripProvider.getTotalExpense(),
                perHeadExpense: tripProvider.getPerHeadExpense(),
                memberSpends: memberSpends,
                memberBalances: memberBalances,
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.person_add),
            tooltip: 'Add Member',
            onPressed: _showAddMemberDialog,
          ),
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, child) {
          final members = tripProvider.currentTripMembers;
          final totalExpense = tripProvider.getTotalExpense();
          final perHead = tripProvider.getPerHeadExpense();

          return Column(
            children: [
              _buildHeaderDashboard(totalExpense, perHead),
              Expanded(
                child: members.isEmpty
                    ? Center(
                        child: Text('No members added yet', style: TextStyle(color: Colors.grey[600], fontSize: 16)),
                      )
                    : ListView.builder(
                        padding: const EdgeInsets.all(16),
                        itemCount: members.length,
                        itemBuilder: (context, index) {
                          final member = members[index];
                          final amountSpent = tripProvider.getMemberTotalSpent(member.id!);
                          final balance = tripProvider.getMemberBalance(member.id!);
                          
                          Color balanceColor = Colors.grey;
                          String balanceText = 'Settled';
                          
                          if (!member.isSettled) {
                            if (balance > 0.01) {
                              balanceColor = Colors.green;
                              balanceText = 'Gets back ₹${balance.toStringAsFixed(2)}';
                            } else if (balance < -0.01) {
                              balanceColor = Colors.red;
                              balanceText = 'Owes ₹${(-balance).toStringAsFixed(2)}';
                            }
                          }

                          return Dismissible(
                            key: Key(member.id ?? UniqueKey().toString()),
                            direction: DismissDirection.endToStart,
                            background: Container(
                              alignment: Alignment.centerRight,
                              padding: const EdgeInsets.only(right: 20),
                              margin: const EdgeInsets.symmetric(vertical: 6),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFEE2E2), // soft light red
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: const Icon(Icons.delete_outline_rounded, color: Colors.red, size: 28),
                            ),
                            confirmDismiss: (direction) {
                              return showDialog(
                                context: context,
                                builder: (ctx) => AlertDialog(
                                  shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                  title: const Text('Remove Member?'),
                                  content: const Text('Are you sure you want to permanently remove this member and their expenses?'),
                                  actions: [
                                    TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop(false)),
                                    TextButton(
                                      child: const Text('Remove', style: TextStyle(color: Colors.red)),
                                      onPressed: () => Navigator.of(ctx).pop(true),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) {
                              Provider.of<TripProvider>(context, listen: false)
                                  .deleteTripMember(member.id!, widget.tripId);
                              ScaffoldMessenger.of(context).showSnackBar(
                                SnackBar(content: Text('${member.name} removed')),
                              );
                            },
                            child: Container(
                              margin: const EdgeInsets.symmetric(vertical: 6.0),
                              decoration: BoxDecoration(
                                color: Colors.white,
                                borderRadius: BorderRadius.circular(16),
                                boxShadow: [
                                  BoxShadow(
                                    color: Colors.black.withOpacity(0.03),
                                    blurRadius: 10,
                                    offset: const Offset(0, 4),
                                  )
                                ],
                              ),
                              child: ExpansionTile(
                                shape: const Border(), // Remove borders
                                leading: Container(
                                  padding: const EdgeInsets.all(10),
                                  decoration: BoxDecoration(
                                    color: member.isSettled ? const Color(0xFFF1F5F9) : const Color(0xFFE0E7FF),
                                    shape: BoxShape.circle,
                                  ),
                                  child: Text(
                                    member.name[0].toUpperCase(), 
                                    style: TextStyle(
                                      color: member.isSettled ? Colors.grey[600] : Colors.indigo,
                                      fontWeight: FontWeight.bold,
                                    )
                                  ),
                                ),
                                title: Row(
                                  children: [
                                    Expanded(
                                      child: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
                                    ),
                                    IconButton(
                                      icon: const Icon(Icons.edit, size: 18, color: Colors.grey),
                                      onPressed: () => _showEditMemberDialog(member),
                                    ),
                                  ],
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text('Spent: ₹${amountSpent.toStringAsFixed(2)}'),
                                    Text(
                                      member.isSettled ? 'Settled' : balanceText,
                                      style: TextStyle(color: balanceColor, fontWeight: FontWeight.w500),
                                    ),
                                  ],
                                ),
                                children: [
                                  ...tripProvider.currentTripExpenses
                                      .where((e) => e.memberId == member.id)
                                      .map((expense) => ListTile(
                                            title: Text(expense.description),
                                            subtitle: Text(expense.date.toLocal().toString().split(' ')[0]),
                                            trailing: Row(
                                              mainAxisSize: MainAxisSize.min,
                                              children: [
                                                Text('₹${expense.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold)),
                                                IconButton(
                                                  icon: const Icon(Icons.edit, size: 18, color: Colors.indigo),
                                                  onPressed: () => _showEditExpenseDialog(expense),
                                                ),
                                                IconButton(
                                                  icon: const Icon(Icons.delete, size: 18, color: Colors.red),
                                                  onPressed: () => tripProvider.deleteTripExpense(expense.id!, widget.tripId),
                                                ),
                                              ],
                                            ),
                                          ))
                                      .toList(),
                                  const Divider(),
                                  Padding(
                                    padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                                    child: Row(
                                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                      children: [
                                        ElevatedButton.icon(
                                          onPressed: () => _showAddExpenseDialog(member.id!, member.name),
                                          icon: const Icon(Icons.add),
                                          label: const Text('Add Expense'),
                                        ),
                                        TextButton.icon(
                                          onPressed: () {
                                            tripProvider.markMemberSettled(member.id!, !member.isSettled, widget.tripId);
                                          },
                                          icon: Icon(member.isSettled ? Icons.undo : Icons.check_circle),
                                          label: Text(member.isSettled ? 'Mark Unsettled' : 'Mark Settled'),
                                          style: TextButton.styleFrom(
                                            foregroundColor: member.isSettled ? Colors.grey : Colors.green,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeaderDashboard(double totalExpense, double perHead) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 2);
    
    return Container(
      width: double.infinity,
      decoration: const BoxDecoration(
        color: Colors.indigo,
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(32),
          bottomRight: Radius.circular(32),
        ),
      ),
      padding: const EdgeInsets.only(left: 20, right: 20, bottom: 30, top: 10),
      child: Column(
        children: [
          const Text(
            'TOTAL EXPENSE',
            style: TextStyle(color: Colors.white60, fontSize: 13, fontWeight: FontWeight.w600, letterSpacing: 1.0),
          ),
          const SizedBox(height: 6),
          Text(
            currencyFormat.format(totalExpense),
            style: const TextStyle(
              color: Colors.white,
              fontSize: 34,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                const Row(
                  children: [
                    Icon(Icons.people_outline, color: Colors.white70, size: 20),
                    SizedBox(width: 8),
                    Text(
                      'Per Head',
                      style: TextStyle(color: Colors.white70, fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ],
                ),
                Text(
                  currencyFormat.format(perHead),
                  style: const TextStyle(color: Colors.white, fontSize: 16, fontWeight: FontWeight.bold),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }
}
