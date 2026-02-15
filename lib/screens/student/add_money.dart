import 'package:flutter/material.dart';
import 'package:flutter_sslcommerz/model/SSLCSdkType.dart';
import 'package:flutter_sslcommerz/model/SSLCTransactionInfoModel.dart';
import 'package:flutter_sslcommerz/model/SSLCommerzInitialization.dart';
import 'package:flutter_sslcommerz/model/SSLCurrencyType.dart';
import 'package:flutter_sslcommerz/sslcommerz.dart';
import 'package:fluttertoast/fluttertoast.dart';
import '../../services/database_service.dart';
import '../../models/user.dart';
import '../../models/transaction.dart';

class AddMoneyScreen extends StatefulWidget {
  final String studentId;
  const AddMoneyScreen({super.key, required this.studentId});

  @override
  _AddMoneyScreenState createState() => _AddMoneyScreenState();
}

class _AddMoneyScreenState extends State<AddMoneyScreen> {
  final _formKey = GlobalKey<FormState>();
  final _amountController = TextEditingController();
  String _errorMessage = '';
  bool _isLoading = false;

  Future<void> _addMoney() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _errorMessage = '';
      });

      final amount = double.parse(_amountController.text);
      final user = await DatabaseService().getUser(widget.studentId);
      if (user == null) {
        setState(() {
          _errorMessage = 'User not found';
          _isLoading = false;
        });
        return;
      }

      try {
        // Initiate SSLCommerz payment
        SSLcommerze sslcommerz = SSLcommerze();
        SSLCTransactionInfoModel result = await sslcommerz.initiatePayment(amount, context);

        // Handle payment result
        if (result.status!.toLowerCase() == "valid") {
          // Payment successful, update user balance and insert transaction
          final updatedUser = User(
            id: user.id,
            password: user.password,
            role: user.role,
            balance: user.balance + amount,
          );

          final transaction = Transaction(
            id: 0,
            userId: user.id,
            type: 'deposit',
            saleId: "Student",
            amount: amount,
            productId: null,
            timestamp: DateTime.now().toIso8601String(),
          );

          await DatabaseService().updateUser(updatedUser);
          await DatabaseService().insertTransaction(transaction);

          Fluttertoast.showToast(
            msg: "Payment Successful! Balance updated.",
            toastLength: Toast.LENGTH_SHORT,
            gravity: ToastGravity.CENTER,
            backgroundColor: Colors.green,
            textColor: Colors.white,
            fontSize: 16.0,
          );

          Navigator.pop(context); // Return to previous screen
        } else if (result.status!.toLowerCase() == "failed") {
          setState(() {
            _errorMessage = 'Transaction failed. Please try again.';
            _isLoading = false;
          });
        } else if (result.status!.toLowerCase() == "closed") {
          setState(() {
            _errorMessage = 'Payment canceled by user.';
            _isLoading = false;
          });
        }
      } catch (e) {
        setState(() {
          _errorMessage = 'Failed to process payment: $e';
          _isLoading = false;
        });
        debugPrint(e.toString());
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Add Money'),
        backgroundColor: Colors.blueAccent,
        elevation: 2,
      ),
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
                onPressed: _isLoading ? null : _addMoney,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blueGrey,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12.0),
                  ),
                ),
                child: _isLoading
                    ? const CircularProgressIndicator(color: Colors.white)
                    : const Text('Add Money (via SSL Commerz)', style: TextStyle(color: Colors.white)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _amountController.dispose();
    super.dispose();
  }
}

class SSLcommerze {
  Future<SSLCTransactionInfoModel> initiatePayment(double amount, BuildContext context) async {
    Sslcommerz sslcommerz = Sslcommerz(
      initializer: SSLCommerzInitialization(
        multi_card_name: "visa,master,bkash",
        currency: SSLCurrencyType.BDT,
        product_category: "Test Product",
        sdkType: SSLCSdkType.TESTBOX, // Use SSLCSdkType.LIVE for production
        store_id: "alexa64b3b55c433ae",
        store_passwd: "alexa64b3b55c433ae@ssl",
        total_amount: amount,
        tran_id: DateTime.now().microsecondsSinceEpoch.toString(),
      ),
    );

    try {
      SSLCTransactionInfoModel result = await sslcommerz.payNow();
      return result;
    } catch (e) {
      debugPrint("Payment error: $e");
      rethrow; // Rethrow to handle in _addMoney
    }
  }
}