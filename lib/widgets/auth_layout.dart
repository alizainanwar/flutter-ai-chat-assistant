import 'package:flutter/material.dart';

import 'auth_brand_panel.dart';

/// Responsive shell for the login / sign up screens.
/// Wide screens: brand panel on the left, form on the right.
/// Phones: a compact brand band on top, form below.
class AuthLayout extends StatelessWidget {
  const AuthLayout({super.key, required this.form});

  final Widget form;

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth >= 800) {
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              const Expanded(flex: 5, child: AuthBrandPanel()),
              Expanded(flex: 6, child: form),
            ],
          );
        }
        return Column(
          children: [
            const AuthBrandHeader(),
            Expanded(child: form),
          ],
        );
      },
    );
  }
}
