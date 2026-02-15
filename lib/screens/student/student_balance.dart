import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/user.dart';

class StudentBalanceScreen extends StatefulWidget {
  final String studentId;
  const StudentBalanceScreen({super.key, required this.studentId});

  @override
  _StudentBalanceScreenState createState() => _StudentBalanceScreenState();
}

class _StudentBalanceScreenState extends State<StudentBalanceScreen> {
  double? _balance;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    final user = await DatabaseService().getUser(widget.studentId);
    setState(() {
      _balance = user?.balance ?? 0.0;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Check Balance',),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),
      backgroundColor: Colors.blue.shade50,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
        child: Text(
          'Balance: ৳${_balance!.toStringAsFixed(2)}',
          style: const TextStyle(
            fontSize: 32,
            fontWeight: FontWeight.bold,
            color: Colors.blueAccent,
          ),
        ),
      ),
    );
  }
}