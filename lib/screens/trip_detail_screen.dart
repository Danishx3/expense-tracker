import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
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
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<TripProvider>(context, listen: false).loadTripDetails(widget.tripId));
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
      appBar: AppBar(
        title: Text(widget.tripName),
        actions: [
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
        ],
      ),
      body: Consumer<TripProvider>(
        builder: (context, tripProvider, child) {
          final members = tripProvider.currentTripMembers;
          final totalExpense = tripProvider.getTotalExpense();
          final perHead = tripProvider.getPerHeadExpense();

          return Column(
            children: [
              Container(
                padding: const EdgeInsets.all(20),
                color: Colors.indigo,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceAround,
                  children: [
                    Column(
                      children: [
                        const Text('Total Expense', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text('₹${totalExpense.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                    Container(height: 40, width: 1, color: Colors.white30),
                    Column(
                      children: [
                        const Text('Per Head', style: TextStyle(color: Colors.white70, fontSize: 14)),
                        const SizedBox(height: 4),
                        Text('₹${perHead.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white, fontSize: 24, fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ],
                ),
              ),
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

                          return Card(
                            margin: const EdgeInsets.only(bottom: 12),
                            child: ExpansionTile(
                              leading: CircleAvatar(
                                backgroundColor: member.isSettled ? Colors.grey : Colors.indigoAccent,
                                child: Text(member.name[0].toUpperCase(), style: const TextStyle(color: Colors.white)),
                              ),
                              title: Text(member.name, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16)),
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
                          );
                        },
                      ),
              ),
            ],
          );
        },
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: _showAddMemberDialog,
        icon: const Icon(Icons.person_add),
        label: const Text('Add Member'),
      ),
    );
  }
}
