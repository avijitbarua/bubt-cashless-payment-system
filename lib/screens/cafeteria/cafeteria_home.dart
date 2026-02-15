import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../activation_screen.dart';
import 'add_product.dart';
import 'remove_product.dart';
import 'modify_product.dart';
import 'transaction_history.dart';
import 'check_balance.dart';
import 'withdraw_money.dart';
import 'manual_sale.dart';

class CafeteriaHomeScreen extends StatefulWidget {
  const CafeteriaHomeScreen({super.key});

  @override
  _CafeteriaHomeScreenState createState() => _CafeteriaHomeScreenState();
}

class _CafeteriaHomeScreenState extends State<CafeteriaHomeScreen> {
  Widget _buildItem(BuildContext context, String label, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding:
                const EdgeInsets.symmetric(vertical: 15.0, horizontal: 30.0),
            backgroundColor: Colors.blueGrey,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            textStyle:
                const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            Navigator.of(context).push(
              MaterialPageRoute(builder: (context) => page),
            );
          },
          child: Text(
            label,
            style: const TextStyle(color: Colors.white),
          ),
        ),
      ),
    );
  }

  Future<void> _deactivateLicense() async {
    // Show confirmation dialog
    bool? confirmDeactivation = await showDialog<bool>(
      context: context, // Use the widget's context
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deactivation'),
          content: const Text(
              'Are you sure you want to deactivate your license? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child:
                  const Text('Deactivate', style: TextStyle(color: Colors.red)),
              onPressed: () {
                Navigator.of(context).pop(true);
              },
            ),
          ],
        );
      },
    );

    if (confirmDeactivation == true) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.remove('activation_key');
      await prefs.remove('activation_date');
      Navigator.of(context).pushReplacement(MaterialPageRoute(
          builder: (_) =>
              const ActivationScreen())); // Use the widget's context
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Center(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20.0),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const SizedBox(height: 50),
                  const Text(
                    'Cafeteria Dashboard',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 40,
                      fontWeight: FontWeight.bold,
                      color: Colors.redAccent,
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Icon(
                    Icons.store,
                    color: Colors.blueAccent,
                    size: 100,
                  ),
                  const SizedBox(height: 20),
                  _buildItem(context, 'Add Product', const AddProductScreen()),
                  _buildItem(
                      context, 'Remove Product', const RemoveProductScreen()),
                  _buildItem(
                      context, 'Modify Product', const ModifyProductScreen()),
                  _buildItem(context, 'Transaction History',
                      const CafeteriaTransactionHistoryScreen()),
                  _buildItem(
                      context, 'Check Balance', const CafeteriaBalanceScreen()),
                  _buildItem(
                      context, 'Withdraw Money', const WithdrawMoneyScreen()),
                  _buildItem(context, 'Manual Sale', const ManualSaleScreen()),
                  Padding(
                    padding: const EdgeInsets.symmetric(vertical: 10.0),
                    child: SizedBox(
                      width: MediaQuery.of(context).size.width * 0.8,
                      child: ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 15.0),
                          backgroundColor: Colors
                              .red.shade700, // Different color for deactivate
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12.0),
                          ),
                          textStyle: const TextStyle(
                              fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                        onPressed:
                            _deactivateLicense, // Call the deactivate license function
                        child: const Text(
                          'Deactivate license',
                          style: TextStyle(color: Colors.white),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
