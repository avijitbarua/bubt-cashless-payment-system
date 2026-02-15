import 'dart:typed_data';
import 'package:flutter/material.dart';
import 'dart:convert';

class Base64ImageDisplay extends StatelessWidget {
  final String base64String;

  const Base64ImageDisplay({super.key, required this.base64String});

  @override
  Widget build(BuildContext context) {
    // Remove the "data:image/jpeg;base64," part from the base64 string if it exists
    String cleanedBase64 = base64String.split(',').last;

    // Decode the base64 string into bytes
    Uint8List bytes = base64Decode(cleanedBase64);

    // Return the image using the decoded bytes as a MemoryImage for CircleAvatar
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(8.0),
        child: CircleAvatar(
          radius: 120,
          backgroundImage: MemoryImage(bytes),
          // Corrected to use MemoryImage
        ),
      ),
    );
  }
}
