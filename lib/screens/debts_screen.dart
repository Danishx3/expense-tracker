import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import '../providers/debt_provider.dart';
import 'add_debt_screen.dart';

class DebtsScreen extends StatefulWidget {
  const DebtsScreen({Key? key}) : super(key: key);

  @override
  State<DebtsScreen> createState() => _DebtsScreenState();
}

class _DebtsScreenState extends State<DebtsScreen> {
  @override
  void initState() {
    super.initState();
    Future.microtask(() =>
        Provider.of<DebtProvider>(context, listen: false).loadDebts());
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF6F8FA),
      appBar: AppBar(
        title: const Text('IOUs & Loans', style: TextStyle(fontWeight: FontWeight.bold, letterSpacing: 0.5)),
        elevation: 0,
        actions: [
          IconButton(
            icon: const Icon(Icons.add_circle_outline),
            tooltip: 'Add Record',
            onPressed: () {
              Navigator.push(context, MaterialPageRoute(builder: (_) => const AddDebtScreen()));
            },
          ),
        ],
      ),
      body: Consumer<DebtProvider>(
        builder: (context, provider, child) {
          return Column(
            children: [
              _buildHeaderDashboard(provider),
              Expanded(
                child: provider.debts.isEmpty
                    ? _buildEmptyState()
                    : ListView.builder(
                        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                        itemCount: provider.debts.length,
                        itemBuilder: (context, index) {
                          final debt = provider.debts[index];
                          final isLent = debt.isOwedToMe; // true = I get back, false = I borrowed
                          
                          return Dismissible(
                            key: Key(debt.id ?? UniqueKey().toString()),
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
                                  title: const Text('Delete Record?'),
                                  content: const Text('Are you sure you want to permanently remove this record?'),
                                  actions: [
                                    TextButton(child: const Text('Cancel'), onPressed: () => Navigator.of(ctx).pop(false)),
                                    TextButton(
                                      child: const Text('Delete', style: TextStyle(color: Colors.red)),
                                      onPressed: () => Navigator.of(ctx).pop(true),
                                    ),
                                  ],
                                ),
                              );
                            },
                            onDismissed: (direction) {
                              provider.deleteDebt(debt.id!);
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
                              child: InkWell(
                                borderRadius: BorderRadius.circular(16),
                                onTap: () {
                                  final amountController = TextEditingController();
                                  DateTime selectedDate = DateTime.now();
                                  
                                  showDialog(
                                    context: context,
                                    builder: (ctx) => StatefulBuilder(
                                      builder: (context, setState) {
                                        return AlertDialog(
                                          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
                                          title: Row(
                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                            children: [
                                              const Text('Payment Details', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                                              IconButton(
                                                padding: EdgeInsets.zero,
                                                constraints: const BoxConstraints(),
                                                icon: const Icon(Icons.edit, size: 20, color: Colors.grey),
                                                onPressed: () {
                                                  final nameCtrl = TextEditingController(text: debt.personName);
                                                  final amountCtrl = TextEditingController(text: debt.amount.toStringAsFixed(2));
                                                  showDialog(
                                                    context: context,
                                                    builder: (c) => AlertDialog(
                                                      title: const Text('Edit Record', style: TextStyle(fontSize: 16)),
                                                      content: Column(
                                                        mainAxisSize: MainAxisSize.min,
                                                        children: [
                                                          TextField(
                                                            controller: nameCtrl,
                                                            decoration: const InputDecoration(labelText: 'Name', border: OutlineInputBorder()),
                                                            autofocus: true,
                                                          ),
                                                          const SizedBox(height: 12),
                                                          TextField(
                                                            controller: amountCtrl,
                                                            decoration: const InputDecoration(labelText: 'Total Amount', border: OutlineInputBorder(), prefixText: '₹ '),
                                                            keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                          ),
                                                        ]
                                                      ),
                                                      actions: [
                                                        TextButton(child: const Text('Cancel'), onPressed: () => Navigator.pop(c)),
                                                        ElevatedButton(
                                                          child: const Text('Save'),
                                                          onPressed: () {
                                                            final newAmount = double.tryParse(amountCtrl.text) ?? debt.amount;
                                                            if (nameCtrl.text.trim().isNotEmpty && newAmount > 0) {
                                                              provider.updateDebt(debt.copyWith(
                                                                personName: nameCtrl.text.trim(),
                                                                amount: newAmount,
                                                              ));
                                                              Navigator.pop(c); // close inner
                                                              Navigator.pop(ctx); // close outer to refresh
                                                            }
                                                          }
                                                        )
                                                      ]
                                                    )
                                                  );
                                                },
                                              ),
                                            ],
                                          ),
                                          content: SingleChildScrollView(
                                            child: SizedBox(
                                              width: double.maxFinite,
                                              child: Column(
                                                mainAxisSize: MainAxisSize.min,
                                                crossAxisAlignment: CrossAxisAlignment.start,
                                                children: [
                                                  Text('Total Amount: ₹${debt.amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.w500)),
                                                  const SizedBox(height: 4),
                                                  Text('Remaining: ₹${(debt.amount - debt.amountPaid).toStringAsFixed(2)}', style: const TextStyle(color: Colors.indigo, fontWeight: FontWeight.bold)),
                                                  
                                                  if (debt.paymentHistory.isNotEmpty) ...[
                                                    const SizedBox(height: 16),
                                                    const Text('Payment History', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13, color: Colors.grey)),
                                                    const SizedBox(height: 8),
                                                    Container(
                                                      constraints: const BoxConstraints(maxHeight: 120),
                                                      decoration: BoxDecoration(
                                                        color: Colors.grey[50],
                                                        borderRadius: BorderRadius.circular(8),
                                                        border: Border.all(color: Colors.grey.shade200),
                                                      ),
                                                      child: ListView.separated(
                                                        shrinkWrap: true,
                                                        padding: const EdgeInsets.all(8),
                                                        itemCount: debt.paymentHistory.length,
                                                        separatorBuilder: (ctx, i) => const Divider(height: 16),
                                                        itemBuilder: (ctx, i) {
                                                          final p = debt.paymentHistory[i];
                                                          final date = DateTime.parse(p['date']);
                                                          final amount = p['amount'];
                                                          return Row(
                                                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                                            children: [
                                                              Text(DateFormat('dd MMM yyyy').format(date.toLocal()), style: const TextStyle(fontSize: 12)),
                                                              Text('₹${amount.toStringAsFixed(2)}', style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12, color: Colors.indigo)),
                                                            ],
                                                          );
                                                        },
                                                      ),
                                                    ),
                                                  ],
                                                  const SizedBox(height: 16),
                                                  if (!debt.isSettled) ...[
                                                    const Divider(),
                                                    const SizedBox(height: 8),
                                                    const Text('Record New Payment', style: TextStyle(fontWeight: FontWeight.w600, fontSize: 13)),
                                                    const SizedBox(height: 12),
                                                    TextField(
                                                      controller: amountController,
                                                      decoration: const InputDecoration(
                                                        hintText: 'Enter amount paid',
                                                        prefixText: '₹ ',
                                                        border: OutlineInputBorder(),
                                                        isDense: true,
                                                      ),
                                                      keyboardType: const TextInputType.numberWithOptions(decimal: true),
                                                      autofocus: true,
                                                    ),
                                                    const SizedBox(height: 8),
                                                    ListTile(
                                                      contentPadding: EdgeInsets.zero,
                                                      title: Text('Date: ${selectedDate.toLocal().toString().split(' ')[0]}', style: const TextStyle(fontSize: 14)),
                                                      trailing: const Icon(Icons.calendar_today, size: 20),
                                                      onTap: () async {
                                                        final pickedDate = await showDatePicker(
                                                          context: context,
                                                          initialDate: selectedDate,
                                                          firstDate: DateTime(2020),
                                                          lastDate: DateTime.now(),
                                                        );
                                                        if (pickedDate != null) {
                                                          setState(() {
                                                            selectedDate = pickedDate;
                                                          });
                                                        }
                                                      },
                                                    ),
                                                  ] else ...[
                                                    const SizedBox(height: 8),
                                                    Container(
                                                      padding: const EdgeInsets.all(12),
                                                      decoration: BoxDecoration(
                                                        color: Colors.green.shade50,
                                                        borderRadius: BorderRadius.circular(8),
                                                      ),
                                                      child: const Row(
                                                        mainAxisAlignment: MainAxisAlignment.center,
                                                        children: [
                                                          Icon(Icons.check_circle, color: Colors.green, size: 20),
                                                          SizedBox(width: 8),
                                                          Text('This record is fully settled!', style: TextStyle(color: Colors.green, fontWeight: FontWeight.bold)),
                                                        ],
                                                      ),
                                                    )
                                                  ]
                                                ],
                                              ),
                                            ),
                                          ),
                                          actions: [
                                            TextButton(child: const Text('Close'), onPressed: () => Navigator.of(ctx).pop()),
                                            if (!debt.isSettled)
                                              ElevatedButton(
                                                child: const Text('Save Payment'),
                                                onPressed: () {
                                                  final payment = double.tryParse(amountController.text) ?? 0.0;
                                                  if (payment > 0) {
                                                    provider.addPartialPayment(debt.id!, payment, selectedDate);
                                                    Navigator.of(ctx).pop();
                                                  }
                                                },
                                              ),
                                          ],
                                        );
                                      },
                                    ),
                                  );
                                },
                                onLongPress: () {
                                  // Quick toggle settled state
                                  provider.toggleSettled(debt.id!, debt.isSettled);
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    SnackBar(content: Text(debt.isSettled ? 'Marked as unsettled' : 'Marked as settled')),
                                  );
                                },
                                child: Padding(
                                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
                                  child: Row(
                                    crossAxisAlignment: CrossAxisAlignment.center,
                                    children: [
                                      Container(
                                        padding: const EdgeInsets.all(10),
                                        decoration: BoxDecoration(
                                          color: isLent ? const Color(0xFFDCFCE7) : const Color(0xFFFEE2E2),
                                          shape: BoxShape.circle,
                                        ),
                                        child: Icon(
                                          isLent ? Icons.arrow_upward_rounded : Icons.arrow_downward_rounded,
                                          color: isLent ? const Color(0xFF22C55E) : const Color(0xFFEF4444),
                                          size: 24,
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Expanded(
                                        child: Column(
                                          mainAxisSize: MainAxisSize.min,
                                          crossAxisAlignment: CrossAxisAlignment.start,
                                          mainAxisAlignment: MainAxisAlignment.center,
                                          children: [
                                            Row(
                                              children: [
                                                Flexible(
                                                  child: Text(
                                                    debt.personName,
                                                    style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Color(0xFF1E293B)),
                                                    overflow: TextOverflow.ellipsis,
                                                  ),
                                                ),
                                                if (debt.isSettled) ...[
                                                  const SizedBox(width: 8),
                                                  Container(
                                                    padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                                                    decoration: BoxDecoration(
                                                      color: Colors.grey[200],
                                                      borderRadius: BorderRadius.circular(12),
                                                    ),
                                                    child: const Text('Settled', style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: Colors.black54)),
                                                  )
                                                ]
                                              ],
                                            ),
                                            const SizedBox(height: 4),
                                            Text(
                                              debt.description ?? (isLent ? 'Lent money' : 'Borrowed money'),
                                              style: TextStyle(color: Colors.grey[500], fontSize: 12),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ],
                                        ),
                                      ),
                                      const SizedBox(width: 16),
                                      Column(
                                        mainAxisSize: MainAxisSize.min,
                                        crossAxisAlignment: CrossAxisAlignment.end,
                                        children: [
                                          Text(
                                            '₹${(debt.amount - debt.amountPaid).toStringAsFixed(2)}',
                                            style: TextStyle(
                                              color: debt.isSettled ? Colors.grey : (isLent ? const Color(0xFF22C55E) : const Color(0xFFEF4444)),
                                              fontWeight: FontWeight.bold,
                                              fontSize: 16,
                                            ),
                                          ),
                                          if (debt.amountPaid > 0)
                                            Padding(
                                              padding: const EdgeInsets.only(top: 2.0),
                                              child: Text(
                                                'of ₹${debt.amount.toStringAsFixed(0)}',
                                                style: TextStyle(color: Colors.grey[500], fontSize: 10),
                                              ),
                                            ),
                                          const SizedBox(height: 4),
                                          Text(
                                            DateFormat('dd MMM').format(debt.date.toLocal()),
                                            style: TextStyle(color: Colors.grey[400], fontSize: 10),
                                          ),
                                        ],
                                      ),
                                    ],
                                  ),
                                ),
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

  Widget _buildHeaderDashboard(DebtProvider provider) {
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
          Row(
            children: [
              Expanded(
                child: _buildDashboardMetric(
                  label: 'MONEY I LENT\n(Get Back)',
                  amount: provider.totalLent,
                  color: const Color(0xFF4ADE80), // Mint Green
                  icon: Icons.arrow_upward_rounded,
                ),
              ),
              Container(width: 1, height: 60, color: Colors.white24),
              Expanded(
                child: _buildDashboardMetric(
                  label: 'MONEY BORROWED\n(To Pay)',
                  amount: provider.totalBorrowed,
                  color: const Color(0xFFFB7185), // Rose Red
                  icon: Icons.arrow_downward_rounded,
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            decoration: BoxDecoration(
              color: Colors.white.withOpacity(0.1),
              borderRadius: BorderRadius.circular(16),
            ),
            child: const Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.info_outline, color: Colors.white70, size: 16),
                SizedBox(width: 8),
                Text(
                  'Long press a record to mark as settled',
                  style: TextStyle(color: Colors.white70, fontSize: 12, fontWeight: FontWeight.w500),
                ),
              ],
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDashboardMetric({
    required String label,
    required double amount,
    required Color color,
    required IconData icon,
  }) {
    final currencyFormat = NumberFormat.currency(symbol: '₹', decimalDigits: 0);
    return Column(
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            Icon(icon, color: color, size: 16),
            const SizedBox(width: 4),
            Text(
              label,
              textAlign: TextAlign.center,
              style: const TextStyle(color: Colors.white70, fontSize: 11, fontWeight: FontWeight.w600, letterSpacing: 0.5),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          currencyFormat.format(amount),
          style: TextStyle(
            fontSize: 24,
            fontWeight: FontWeight.bold,
            color: color,
          ),
        ),
      ],
    );
  }

  Widget _buildEmptyState() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.handshake_outlined, size: 72, color: Colors.grey[400]),
          const SizedBox(height: 16),
          Text(
            'No records found',
            style: TextStyle(fontSize: 18, color: Colors.grey[600], fontWeight: FontWeight.w600),
          ),
          const SizedBox(height: 6),
          Text(
            'Add IOUs or Loans to see them here',
            style: TextStyle(fontSize: 14, color: Colors.grey[400]),
          ),
        ],
      ),
    );
  }
}
