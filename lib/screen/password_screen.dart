import 'package:flutter/material.dart';
import '../barcode_reader/base64ImageDisplay.dart'; // For working with bytes

class PasswordScreen extends StatefulWidget {
  final String barcodeValue;
  final double amount;
  final String? studentProfileImage;
  final String? studentName;
  final String? studentProgram;

  const PasswordScreen(
      {super.key,
      required this.barcodeValue,
      required this.amount,
      this.studentName,
      this.studentProgram,
      this.studentProfileImage});

  @override
  State<PasswordScreen> createState() => _PasswordScreenState();
}

class _PasswordScreenState extends State<PasswordScreen> {
  bool isLoading = true;
  String errorMessage = '';
  bool _isHidden = true;
  final TextEditingController nameController = TextEditingController();
  @override
  void initState() {
    super.initState();
  }

  void _togglePasswordView() {
    setState(() {
      _isHidden = !_isHidden;
    });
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
          child: _buildStudentDetails(),
        ),
      ),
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
            base64String: widget.studentProfileImage ?? '',
          ),
          const SizedBox(height: 20),
          _buildDetailRow('Name', widget.studentName!),
          _buildDetailRow('Program', widget.studentProgram!),
          const SizedBox(
            height: 20,
          ),
          Center(
            child: Container(
              padding: EdgeInsets.symmetric(
                horizontal: screenWidth * 0.25,
                vertical: screenHeight * 0.02,
              ),
              decoration: BoxDecoration(
                color: Colors.teal[50],
                borderRadius: BorderRadius.circular(10.0),
              ),
              child: Text(
                "${widget.amount} TK",
                style: TextStyle(
                  fontSize: screenWidth * 0.05, // Dynamically adjust font size
                ),
              ),
            ),
          ),
          const SizedBox(
            height: 20,
          ),
          const Text(
            "Enter Your Password",
            style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
          ),
          const SizedBox(
            height: 10,
          ),
          TextField(
            obscureText: _isHidden,
            controller: nameController,
            keyboardType:
                TextInputType.visiblePassword, // Set keyboard type to number
            decoration: InputDecoration(
              labelText: "Enter the password",
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
              ),
              suffix: InkWell(
                onTap: _togglePasswordView,
                child: Icon(
                  _isHidden ? Icons.visibility : Icons.visibility_off,
                ),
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
            onPressed: () {},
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
              'Submit',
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
