import 'package:flutter/material.dart';

/// The QYVERO logo at the top of the login / sign up card.
class AuthLogoMark extends StatelessWidget {
  const AuthLogoMark({super.key});

  @override
  Widget build(BuildContext context) {
    return ClipRRect(
      borderRadius: BorderRadius.circular(16),
      child: Image.asset(
        'assets/images/qyvero_logo.png',
        width: 150,
        fit: BoxFit.cover,
      ),
    );
  }
}
