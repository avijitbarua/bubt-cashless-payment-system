import 'package:cashless/screen/password_screen.dart';
import 'package:flutter/material.dart';
import 'package:http/http.dart' as http;
import 'dart:convert';
import '../api/env.dart';
import 'base64ImageDisplay.dart';

class BarcodeDetailsScreen extends StatefulWidget {
  final String barcodeValue;

  const BarcodeDetailsScreen({super.key, required this.barcodeValue});

  @override
  _BarcodeDetailsScreenState createState() => _BarcodeDetailsScreenState();
}

class _BarcodeDetailsScreenState extends State<BarcodeDetailsScreen> {
  Map<String, dynamic>? studentData;
  bool isLoading = true;
  String errorMessage = '';
  final TextEditingController nameController = TextEditingController();
  @override
  void initState() {
    super.initState();
    _fetchStudentData();
  }

  Future<void> _fetchStudentData() async {
    var api= Env.API_KEY;
    final url =
        '$api?id=${widget.barcodeValue}&type=stdVerify';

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

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        backgroundColor: Colors.white,
        appBar: AppBar(
          backgroundColor: Colors.blueGrey,
          foregroundColor: Colors.white,
          title: Text(
            "ID: ${widget.barcodeValue}",
            style: const TextStyle(fontWeight: FontWeight.bold),
          ),
          centerTitle: true,
          elevation: 4.0,
        ),
        body: Padding(
          padding: const EdgeInsets.all(16.0),
          child: isLoading
              ? const Center(child: CircularProgressIndicator())
              : errorMessage.isNotEmpty
                  ? _buildErrorMessage()
                  : studentData == null
                      ? const Text(
                          'No data available',
                          style: TextStyle(fontSize: 18, color: Colors.black),
                        )
                      : _buildStudentDetails(),
        ),
      ),
    );
  }

  Widget _buildErrorMessage() {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        const Icon(
          Icons.error_outline,
          color: Colors.red,
          size: 40,
        ),
        const SizedBox(height: 10),
        Text(
          errorMessage,
          style: const TextStyle(fontSize: 18, color: Colors.red),
          textAlign: TextAlign.center,
        ),
      ],
    );
  }

  Widget _buildStudentDetails() {
    final screenWidth = MediaQuery.of(context).size.width;
    final screenHeight = MediaQuery.of(context).size.height;

    return SingleChildScrollView(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Base64ImageDisplay(
            base64String: studentData!['gazo'] ?? '',
          ),
          const SizedBox(height: 20),
          _buildDetailRow('Name', studentData!['sis_std_name'] ?? ''),
          _buildDetailRow('Program', studentData!['sis_std_prgrm_sn'] ?? ''),
          _buildDetailRow('Email', studentData!['sis_std_email'] ?? ''),
          const SizedBox(
            height: 20,
          ),
          Container(
            padding: EdgeInsets.symmetric(
              horizontal: screenWidth * 0.1,
              vertical: screenHeight * 0.02,
            ),
            decoration: BoxDecoration(
              color: Colors.teal[50],
              borderRadius: BorderRadius.circular(10.0),
            ),
            child: Text(
              "Make Payment for the Cafeteria",
              textAlign: TextAlign.center,
              style: TextStyle(
                  fontSize: screenWidth * 0.06,
                  fontWeight: FontWeight.bold,
                color: Colors.redAccent// Dynamically adjust font size
                  ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          const Text(
            "Enter the amount of the bill",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(height: 10,),
          TextField(
            controller: nameController,
            keyboardType: TextInputType.number, // Set keyboard type to number
            decoration: InputDecoration(
              labelText: "Enter the amount",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              contentPadding:
                  const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
              filled: true,
              fillColor: Colors.blueGrey[50],
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          ElevatedButton(
            onPressed: () {
              double? amount = double.tryParse(nameController.text);

              if (amount != null) {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => PasswordScreen(
                      barcodeValue: widget.barcodeValue,
                      amount: amount,
                      studentName: studentData!['sis_std_name'] ?? '',
                      studentProgram: studentData!['sis_std_prgrm_sn'] ?? '',
                      studentProfileImage: studentData!['gazo'] ?? '',
                    ),
                  ),
                );
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(content: Text('Please enter a valid amount')),
                );
              }
            },
            style: ElevatedButton.styleFrom(
              foregroundColor: Colors.white,
              backgroundColor: Colors.blueGrey,
              minimumSize: Size(
                MediaQuery.of(context).size.width - 40,
                50,
              ),
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.0),
              ),
            ),
            child: const Text(
              'Continue',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
              ),
            ),
          )
        ],
      ),
    );
  }

  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          Text(
            '$label: ',
            style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
          ),
          Expanded(
            child: Text(
              value.isEmpty ? 'N/A' : value,
              style: const TextStyle(fontSize: 18, color: Colors.black54),
            ),
          ),
        ],
      ),
    );
  }
}
