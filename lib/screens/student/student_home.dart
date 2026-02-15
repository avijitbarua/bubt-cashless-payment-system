import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'package:shared_preferences/shared_preferences.dart';
import '../../api/env.dart';
import '../../barcode_reader/base64ImageDisplay.dart';
import 'student_balance.dart';
import 'student_transaction_history.dart';
import 'add_money.dart';
import '../activation_screen.dart'; // Import ActivationScreen


class StudentHomeScreen extends StatefulWidget {
  final String studentId;

  const StudentHomeScreen({super.key, required this.studentId});

  @override
  _StudentHomeScreenState createState() => _StudentHomeScreenState();
}

class _StudentHomeScreenState extends State<StudentHomeScreen> {
  Map<String, dynamic>? studentData;
  bool isLoading = true;
  String errorMessage = '';

  @override
  void initState() {
    super.initState();
    _fetchStudentData();
  }

  Future<void> _fetchStudentData() async {
    final url =
        '${Env.API_KEY}?id=${widget.studentId}&type=stdVerify';

    try {
      final response = await http.get(Uri.parse(url));
      if (response.statusCode == 200) {
        final data = json.decode(response.body);
        setState(() {
          studentData = data;
          isLoading = false;
        });
      } else {
        setState(() {
          errorMessage = 'Failed to load data';
          isLoading = false;
        });
      }
    } catch (e) {
      setState(() {
        errorMessage = 'Error: $e';
        isLoading = false;
      });
    }
  }

  Widget _buildItem(BuildContext context, String label, Widget page) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10.0),
      child: SizedBox(
        width: MediaQuery.of(context).size.width * 0.8,
        child: ElevatedButton(
          style: ElevatedButton.styleFrom(
            padding: const EdgeInsets.symmetric(vertical: 15.0),
            backgroundColor: Colors.blueGrey,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(12.0),
            ),
            textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          onPressed: () {
            Navigator.of(context).push(MaterialPageRoute(builder: (_) => page));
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
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          title: const Text('Confirm Deactivation'),
          content: const Text('Are you sure you want to deactivate your license? This action cannot be undone.'),
          actions: <Widget>[
            TextButton(
              child: const Text('Cancel'),
              onPressed: () {
                Navigator.of(context).pop(false);
              },
            ),
            TextButton(
              child: const Text('Deactivate', style: TextStyle(color: Colors.red)),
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
      Navigator.of(context).pushReplacement(MaterialPageRoute(builder: (_) => const ActivationScreen()));
    }
  }
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: SafeArea(
        child: Center(
          child: isLoading
              ? const CircularProgressIndicator()
              : errorMessage.isNotEmpty
              ? Text(
            errorMessage,
            style: const TextStyle(color: Colors.red),
          )
              : Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Student Dashboard',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 40,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 20),
                studentData?['gazo'] == null || studentData!['gazo'].isEmpty
                    ? const Icon(
                  Icons.person,
                  color: Colors.blueAccent,
                  size: 100,
                )
                    : Base64ImageDisplay(base64String: studentData!['gazo']),
                const SizedBox(height: 20),
                _buildItem(context, 'Check Balance',
                    StudentBalanceScreen(studentId: widget.studentId)),
                _buildItem(context, 'Transaction History',
                    StudentTransactionHistoryScreen(studentId: widget.studentId)),
                _buildItem(context, 'Add Money',
                    AddMoneyScreen(studentId: widget.studentId)),
                Padding(
                  padding: const EdgeInsets.symmetric(vertical: 10.0),
                  child: SizedBox(
                    width: MediaQuery.of(context).size.width * 0.8,
                    child: ElevatedButton(
                      style: ElevatedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(vertical: 15.0),
                        backgroundColor: Colors.red.shade700, // Different color for deactivate
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(12.0),
                        ),
                        textStyle: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                      ),
                      onPressed: _deactivateLicense, // Call the deactivate license function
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
    );
  }
}
