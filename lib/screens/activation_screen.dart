import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'cafeteria/cafeteria_home.dart';
import 'student/student_login.dart';

class ActivationScreen extends StatefulWidget {
  const ActivationScreen({super.key});

  @override
  _ActivationScreenState createState() => _ActivationScreenState();
}

class _ActivationScreenState extends State<ActivationScreen> {
  final TextEditingController _keyController = TextEditingController();
  String _errorMessage = '';
  bool _isLoading = false;

  final List<Map<String, dynamic>> licenseKeys = [
    {"key": "AKX7-9P2Q-W4T8-R5Y3", "expiration_date": "2025-12-31", "role": "student"},
    {"key": "B3N6-Z8M1-K9J4-X2P7", "expiration_date": "2026-03-15", "role": "cafeteria"},
    {"key": "C5V2-L6T9-F3R8-Q1W4", "expiration_date": "2025-09-30", "role": "student"},
    {"key": "D9Y1-H2K7-M4N3-P8X6", "expiration_date": "2026-06-01", "role": "cafeteria"},
    {"key": "E4R8-T3Y9-G1W5-Z6Q2", "expiration_date": "2025-11-20", "role": "student"},
  ];

  @override
  void initState() {
    super.initState();
    _checkActivationStatus();
  }

  Future<void> _checkActivationStatus() async {
    final prefs = await SharedPreferences.getInstance();
    final savedKey = prefs.getString('activation_key');
    final activationDate = prefs.getString('activation_date');

    if (savedKey != null && activationDate != null) {
      final keyData = licenseKeys.firstWhere(
            (key) => key['key'] == savedKey,
        orElse: () => {},
      );

      if (keyData.isNotEmpty) {
        final expirationDate = DateTime.parse(keyData['expiration_date']);
        if (DateTime.now().isBefore(expirationDate)) {
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(
              builder: (context) => keyData['role'] == 'student'
                  ? const StudentLoginScreen()
                  : const CafeteriaHomeScreen(),
            ),
          );
        } else {
          await prefs.remove('activation_key');
          await prefs.remove('activation_date');
        }
      }
    }
  }

  Future<void> _activateKey() async {
    setState(() {
      _isLoading = true;
      _errorMessage = '';
    });

    final enteredKey = _keyController.text.trim();
    final keyData = licenseKeys.firstWhere(
          (key) => key['key'] == enteredKey,
      orElse: () => {},
    );

    if (keyData.isEmpty) {
      setState(() {
        _errorMessage = 'Invalid key. Please try again.';
        _isLoading = false;
      });
      return;
    }

    final expirationDate = DateTime.parse(keyData['expiration_date']);
    if (DateTime.now().isAfter(expirationDate)) {
      setState(() {
        _errorMessage = 'This key has expired.';
        _isLoading = false;
      });
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('activation_key', enteredKey);
    await prefs.setString('activation_date', DateTime.now().toIso8601String());

    setState(() {
      _isLoading = false;
    });

    Navigator.pushReplacement(
      context,
      MaterialPageRoute(
        builder: (context) => keyData['role'] == 'student'
            ? const StudentLoginScreen()
            : const CafeteriaHomeScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: Colors.blue.shade50,
      body: SafeArea(
        child: Center(
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20.0),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Text(
                  'Activate Your App',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    color: Colors.redAccent,
                  ),
                ),
                const SizedBox(height: 20),
                const Icon(
                  Icons.lock,
                  color: Colors.blueAccent,
                  size: 100,
                ),
                const SizedBox(height: 20),
                const Text(
                  'Enter your license key to activate',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 18,
                    color: Colors.blueAccent,
                  ),
                ),
                const SizedBox(height: 20),
                TextField(
                  controller: _keyController,
                  decoration: InputDecoration(
                    border: OutlineInputBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                    labelText: 'License Key',
                    errorText: _errorMessage.isNotEmpty ? _errorMessage : null,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 20),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 15.0, horizontal: 30.0),
                    backgroundColor: Colors.blueGrey,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12.0),
                    ),
                  ),
                  onPressed: _isLoading ? null : _activateKey,
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : const Text(
                    'Activate',
                    style: TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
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