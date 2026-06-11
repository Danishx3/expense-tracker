import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/trip.dart';
import '../models/trip_member.dart';
import '../models/trip_expense.dart';

class PdfHelper {
  static Future<void> printTripDetails({
    required TripModel trip,
    required List<TripMemberModel> members,
    required List<TripExpenseModel> expenses,
    required double totalExpense,
    required double perHeadExpense,
    required Map<String, double> memberSpends,
    required Map<String, double> memberBalances,
  }) async {
    final pdf = pw.Document();

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        build: (context) => [
          pw.Header(
            level: 0,
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Text('Trip Expenses Report', style: pw.TextStyle(fontSize: 24, fontWeight: pw.FontWeight.bold)),
                pw.Text(trip.date.toLocal().toString().split(' ')[0], style: const pw.TextStyle(fontSize: 14)),
              ],
            ),
          ),
          pw.SizedBox(height: 10),
          pw.Text('Trip Name: ${trip.name}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 20),

          // Summary Section
          pw.Container(
            padding: const pw.EdgeInsets.all(10),
            decoration: pw.BoxDecoration(
              border: pw.Border.all(color: PdfColors.grey),
              borderRadius: const pw.BorderRadius.all(pw.Radius.circular(5)),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceAround,
              children: [
                pw.Column(
                  children: [
                    pw.Text('Total Expense', style: const pw.TextStyle(color: PdfColors.grey700)),
                    pw.Text('Rs. ${totalExpense.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
                pw.Column(
                  children: [
                    pw.Text('Per Head', style: const pw.TextStyle(color: PdfColors.grey700)),
                    pw.Text('Rs. ${perHeadExpense.toStringAsFixed(2)}', style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold)),
                  ],
                ),
              ],
            ),
          ),
          pw.SizedBox(height: 20),

          // Members Summary Table
          pw.Text('Members Summary', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Member Name', 'Total Spent', 'Balance Status', 'Settled'],
            data: members.map((member) {
              final spend = memberSpends[member.id] ?? 0.0;
              final balance = memberBalances[member.id] ?? 0.0;
              String balanceStr = 'Settled';
              if (!member.isSettled) {
                if (balance > 0.01) {
                  balanceStr = 'Gets back Rs. ${balance.toStringAsFixed(2)}';
                } else if (balance < -0.01) {
                  balanceStr = 'Owes Rs. ${(-balance).toStringAsFixed(2)}';
                }
              }
              return [
                member.name,
                'Rs. ${spend.toStringAsFixed(2)}',
                balanceStr,
                member.isSettled ? 'Yes' : 'No',
              ];
            }).toList(),
          ),
          pw.SizedBox(height: 20),

          // Expenses List Table
          pw.Text('All Expenses List', style: pw.TextStyle(fontSize: 16, fontWeight: pw.FontWeight.bold)),
          pw.SizedBox(height: 10),
          pw.TableHelper.fromTextArray(
            headers: ['Member', 'Description', 'Amount', 'Date'],
            data: expenses.map((expense) {
              final memberName = members.firstWhere((m) => m.id == expense.memberId, orElse: () => TripMemberModel(tripId: '', name: 'Unknown')).name;
              return [
                memberName,
                expense.description,
                'Rs. ${expense.amount.toStringAsFixed(2)}',
                expense.date.toLocal().toString().split(' ')[0],
              ];
            }).toList(),
          ),
        ],
      ),
    );

    await Printing.layoutPdf(
      onLayout: (PdfPageFormat format) async => pdf.save(),
    );
  }
}
