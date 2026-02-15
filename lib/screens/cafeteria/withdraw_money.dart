import 'package:flutter/material.dart';
import '../../services/database_service.dart';
import '../../models/user.dart';
import '../../models/transaction.dart';

class WithdrawMoneyScreen extends StatefulWidget {
  const WithdrawMoneyScreen({super.key});

  @override
  _WithdrawMoneyScreenState createState() => _WithdrawMoneyScreenState();
}

class _WithdrawMoneyScreenState extends State<WithdrawMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _errorMessage = '';

  Future<void> _withdrawMoney() async {
    if (_formKey.currentState!.validate()) {
      final amount = double.parse(_amountController.text);
      final user = await DatabaseService().getUser('cafeteria'); // Assuming cafeteria ID
      if (user == null || user.balance < amount) {
        setState(() {
          _errorMessage = 'Insufficient balance';
        });
        return;
      }

      final updatedUser = User(
        id: user.id,
        password: user.password,
        role: user.role,
        balance: user.balance - amount,
      );

      final transaction = Transaction(
        id: 0, // Will be set by SQLite
        userId: user.id,
        type: 'withdrawal',
        saleId: 'cafeteria',
        amount: amount,
        productId: null,
        timestamp: DateTime.now().toIso8601String(),
      );

      try {
        await DatabaseService().updateUser(updatedUser);
        await DatabaseService().insertTransaction(transaction);
        Navigator.pop(context);
      } catch (e) {
        setState(() {
          _errorMessage = 'Failed to withdraw: $e';
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Withdraw Money')),
      backgroundColor: Colors.blue.shade50,
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: Column(
            children: [
              TextFormField(
                controller: _amountController,
                decoration: const InputDecoration(labelText: 'Amount'),
                keyboardType: TextInputType.number,
                validator: (value) {
                  if (value!.isEmpty) return 'Enter amount';
                  if (double.tryParse(value) == null) return 'Enter a valid number';
                  return null;
                },
              ),
              const SizedBox(height: 20),
              if (_errorMessage.isNotEmpty)
                Text(_errorMessage, style: const TextStyle(color: Colors.red)),
              ElevatedButton(
                onPressed: _withdrawMoney,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                child: const Text('Withdraw', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }
}