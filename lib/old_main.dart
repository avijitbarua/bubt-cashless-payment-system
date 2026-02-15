// import 'package:flutter/material.dart';
// import 'package:shared_preferences/shared_preferences.dart';
// import 'barcode_reader/barcode_scanner_simple.dart';
//
// void main() {
//   runApp(
//     const MyApp(),
//   );
// }
//
// class MyApp extends StatelessWidget {
//   const MyApp({super.key});
//
//   @override
//   Widget build(BuildContext context) {
//     return MaterialApp(
//       debugShowCheckedModeBanner: false,
//       title: 'Cash Less Payment',
//       theme: ThemeData(
//         primarySwatch: Colors.blueGrey,
//         hintColor: Colors.orange,
//         visualDensity: VisualDensity.adaptivePlatformDensity,
//       ),
//       home: const ActivationScreen(),
//     );
//   }
// }
//
// class ActivationScreen extends StatefulWidget {
//   const ActivationScreen({super.key});
//
//   @override
//   _ActivationScreenState createState() => _ActivationScreenState();
// }
//
// class _ActivationScreenState extends State<ActivationScreen> {
//   final TextEditingController _keyController = TextEditingController();
//   String _errorMessage = '';
//   bool _isLoading = false;
//
//   // Sample license keys data
//   final List<Map<String, dynamic>> licenseKeys = [
//     {"key": "AKX7-9P2Q-W4T8-R5Y3", "expiration_date": "2025-12-31"},
//     {"key": "B3N6-Z8M1-K9J4-X2P7", "expiration_date": "2026-03-15"},
//     {"key": "C5V2-L6T9-F3R8-Q1W4", "expiration_date": "2025-09-30"},
//     {"key": "D9Y1-H2K7-M4N3-P8X6", "expiration_date": "2026-06-01"},
//     {"key": "E4R8-T3Y9-G1W5-Z6Q2", "expiration_date": "2025-11-20"},
//   ];
//
//   @override
//   void initState() {
//     super.initState();
//     _checkActivationStatus();
//   }
//
//   Future<void> _checkActivationStatus() async {
//     final prefs = await SharedPreferences.getInstance();
//     final savedKey = prefs.getString('activation_key');
//     final activationDate = prefs.getString('activation_date');
//
//     if (savedKey != null && activationDate != null) {
//       final keyData = licenseKeys.firstWhere(
//             (key) => key['key'] == savedKey,
//         orElse: () => {},
//       );
//
//       if (keyData.isNotEmpty) {
//         final expirationDate = DateTime.parse(keyData['expiration_date']);
//         if (DateTime.now().isBefore(expirationDate)) {
//           // Key is valid and not expired, navigate to home
//           Navigator.pushReplacement(
//             context,
//             MaterialPageRoute(builder: (context) => const MyHome()),
//           );
//         } else {
//           // Key expired, clear preferences
//           await prefs.remove('activation_key');
//           await prefs.remove('activation_date');
//         }
//       }
//     }
//   }
//
//   Future<void> _activateKey() async {
//     setState(() {
//       _isLoading = true;
//       _errorMessage = '';
//     });
//
//     final enteredKey = _keyController.text.trim();
//     final keyData = licenseKeys.firstWhere(
//           (key) => key['key'] == enteredKey,
//       orElse: () => {},
//     );
//
//     if (keyData.isEmpty) {
//       setState(() {
//         _errorMessage = 'Invalid key. Please try again.';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     final expirationDate = DateTime.parse(keyData['expiration_date']);
//     if (DateTime.now().isAfter(expirationDate)) {
//       setState(() {
//         _errorMessage = 'This key has expired.';
//         _isLoading = false;
//       });
//       return;
//     }
//
//     // Save the valid key and activation date to SharedPreferences
//     final prefs = await SharedPreferences.getInstance();
//     await prefs.setString('activation_key', enteredKey);
//     await prefs.setString('activation_date', DateTime.now().toIso8601String());
//
//     setState(() {
//       _isLoading = false;
//     });
//
//     // Navigate to home screen
//     Navigator.pushReplacement(
//       context,
//       MaterialPageRoute(builder: (context) => const MyHome()),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.blue.shade50,
//       body: SafeArea(
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text(
//                   'Activate Your App',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 32,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.redAccent,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 const Icon(
//                   Icons.lock,
//                   color: Colors.blueAccent,
//                   size: 100,
//                 ),
//                 const SizedBox(height: 20),
//                 const Text(
//                   'Enter your license key to activate',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 18,
//                     color: Colors.blueAccent,
//                   ),
//                 ),
//                 const SizedBox(height: 20),
//                 TextField(
//                   controller: _keyController,
//                   decoration: InputDecoration(
//                     border: OutlineInputBorder(
//                       borderRadius: BorderRadius.circular(12.0),
//                     ),
//                     labelText: 'License Key',
//                     errorText: _errorMessage.isNotEmpty ? _errorMessage : null,
//                   ),
//                   textAlign: TextAlign.center,
//                 ),
//                 const SizedBox(height: 20),
//                 ElevatedButton(
//                   style: ElevatedButton.styleFrom(
//                     padding: const EdgeInsets.symmetric(
//                         vertical: 15.0, horizontal: 30.0),
//                     backgroundColor: Colors.blueGrey,
//                     shape: RoundedRectangleBorder(
//                       borderRadius: BorderRadius.circular(12.0),
//                     ),
//                   ),
//                   onPressed: _isLoading ? null : _activateKey,
//                   child: _isLoading
//                       ? const CircularProgressIndicator(color: Colors.white)
//                       : const Text(
//                     'Activate',
//                     style: TextStyle(
//                       fontSize: 18,
//                       fontWeight: FontWeight.bold,
//                       color: Colors.white,
//                     ),
//                   ),
//                 ),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
//
// class MyHome extends StatelessWidget {
//   const MyHome({super.key});
//
//   Widget _buildItem(BuildContext context, String label, Widget page) {
//     return Padding(
//       padding: const EdgeInsets.symmetric(vertical: 10.0, horizontal: 20.0),
//       child: SizedBox(
//         width: MediaQuery.of(context).size.width * 0.8,
//         child: ElevatedButton(
//           style: ElevatedButton.styleFrom(
//             padding:
//             const EdgeInsets.symmetric(vertical: 15.0, horizontal: 30.0),
//             backgroundColor: Colors.blueGrey,
//             shape: RoundedRectangleBorder(
//               borderRadius: BorderRadius.circular(12.0),
//             ),
//             textStyle: const TextStyle(
//                 fontSize: 18, fontWeight: FontWeight.bold, color: Colors.white),
//           ),
//           onPressed: () {
//             Navigator.of(context).push(
//               MaterialPageRoute(
//                 builder: (context) => page,
//               ),
//             );
//           },
//           child: Text(
//             label,
//             style: const TextStyle(color: Colors.white),
//           ),
//         ),
//       ),
//     );
//   }
//
//   @override
//   Widget build(BuildContext context) {
//     return Scaffold(
//       backgroundColor: Colors.blue.shade50,
//       body: SafeArea(
//         child: Center(
//           child: Padding(
//             padding: const EdgeInsets.symmetric(horizontal: 20.0),
//             child: Column(
//               mainAxisAlignment: MainAxisAlignment.center,
//               children: [
//                 const Text(
//                   'Cafeteria',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 64,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.redAccent,
//                   ),
//                 ),
//                 const SizedBox(height: 10),
//                 const Icon(
//                   Icons.payment,
//                   color: Colors.blueAccent,
//                   size: 200,
//                 ),
//                 const SizedBox(height: 20),
//                 const Text(
//                   'Welcome to Cashless Payments!',
//                   textAlign: TextAlign.center,
//                   style: TextStyle(
//                     fontSize: 24,
//                     fontWeight: FontWeight.bold,
//                     color: Colors.blueAccent,
//                   ),
//                 ),
//                 const SizedBox(height: 40),
//                 _buildItem(context, 'Scan ID', const BarcodeScannerScreen()),
//                 const SizedBox(height: 20),
//               ],
//             ),
//           ),
//         ),
//       ),
//     );
//   }
// }
