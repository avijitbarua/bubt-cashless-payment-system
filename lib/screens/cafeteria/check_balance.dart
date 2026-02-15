import 'package:flutter/material.dart';
import '../../services/database_service.dart';

class CafeteriaBalanceScreen extends StatefulWidget {
  const CafeteriaBalanceScreen({super.key});

  @override
  _CafeteriaBalanceScreenState createState() => _CafeteriaBalanceScreenState();
}

class _CafeteriaBalanceScreenState extends State<CafeteriaBalanceScreen> {
  late double _balance;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadBalance();
  }

  Future<void> _loadBalance() async {
    var balance =
        await DatabaseService().getUser("Cafeteria"); // Assuming cafeteria ID
    setState(() {
      _balance = balance!.balance;
      _isLoading = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Check Balance'),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),
      backgroundColor: Colors.blue.shade50,
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : Center(
              child: Text(
                'Balance: ৳${_balance.toStringAsFixed(2)}',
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
