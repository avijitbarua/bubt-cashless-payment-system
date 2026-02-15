import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import '../../services/database_service.dart';
import '../../models/transaction.dart';

class StudentTransactionHistoryScreen extends StatefulWidget {
  final String studentId;
  const StudentTransactionHistoryScreen({super.key, required this.studentId});

  @override
  State<StudentTransactionHistoryScreen> createState() =>
      _StudentTransactionHistoryScreenState();
}

class _StudentTransactionHistoryScreenState
    extends State<StudentTransactionHistoryScreen> {
  List<Transaction> _transactions = [];
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTransactions();
  }

  Future<void> _loadTransactions() async {
    final transactions =
        await DatabaseService().getTransactions(widget.studentId);
    setState(() {
      _transactions = transactions;
      _isLoading = false;
    });
  }

  String formatDateTime(DateTime dateTime) {
    return DateFormat.yMMMd().add_jm().format(dateTime);
  }

  IconData getTransactionIcon(String type) {
    switch (type.toLowerCase()) {
      case 'purchase':
        return Icons.shopping_cart;
      case 'refund':
        return Icons.replay;
      default:
        return Icons.receipt_long;
    }
  }

  Color getTransactionColor(String type) {
    switch (type.toLowerCase()) {
      case 'purchase':
        return Colors.green.shade50;
      case 'refund':
        return Colors.red.shade50;
      default:
        return Colors.grey.shade100;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Transaction History'),
        backgroundColor: Colors.blueAccent,
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _transactions.isEmpty
              ? const Center(child: Text("No transactions available."))
              : ListView.builder(
                  itemCount: _transactions.length,
                  padding: const EdgeInsets.all(8),
                  itemBuilder: (context, index) {
                    final transaction = _transactions[index];
                    return Card(
                      color: getTransactionColor(transaction.type),
                      elevation: 3,
                      margin: const EdgeInsets.symmetric(
                          vertical: 6, horizontal: 4),
                      child: ListTile(
                        leading: CircleAvatar(
                          backgroundColor: Colors.blue.shade100,
                          child: Icon(getTransactionIcon(transaction.type),
                              color: Colors.blueAccent),
                        ),
                        title: Text(
                          '${transaction.type.toUpperCase().replaceAll('SALE', 'BUY')} - ৳${transaction.amount.toStringAsFixed(2)}',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                        subtitle: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            // Text('User ID: ${transaction.userId}'),
                            Text(transaction.type == 'deposit'
                                ? 'Add money by ssl commerze'
                                : 'Product ID: ${transaction.productId}'),
                            Text('Date: ${(transaction.timestamp)}'),
                          ],
                        ),
                        trailing: const Icon(Icons.chevron_right),
                      ),
                    );
                  },
                ),
    );
  }
}
