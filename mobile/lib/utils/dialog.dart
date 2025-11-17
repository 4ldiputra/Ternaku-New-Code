// lib/utils/dialog.dart
import 'package:flutter/material.dart';
import '../screens/login_screen.dart';

void showLoginRequiredDialog(BuildContext context) {
  showDialog(
    context: context,
    builder: (ctx) => AlertDialog(
      title: const Text('Login Diperlukan'),
      content: const Text('Anda harus login untuk melihat ini dan mengakses fitur lainnya.'),
      actions: [
        TextButton(
          child: const Text('Batal'),
          onPressed: () {
            Navigator.of(ctx).pop();
          },
        ),
        
        ElevatedButton(
          child: const Text('Login'),
          onPressed: () {
            Navigator.of(ctx).pop(); 
            Navigator.pushReplacement(
              context, 
              MaterialPageRoute(builder: (context) => const LoginScreen()),
            );
          },
        ),
      ],
    ),
  );
}