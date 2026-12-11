// ignore_for_file: deprecated_member_use

import 'package:flutter/material.dart';

/// Temporary screen for `/arrival-check`. Step 5B builds the real one.
class ArrivalCheckPlaceholderScreen extends StatelessWidget {
  const ArrivalCheckPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('تأكيد الوصول')),
      body: const Center(child: Text('تأكيد الوصول')),
    );
  }
}

/// Temporary screen for `/escalation`. Step 5B builds the real one.
class EscalationPlaceholderScreen extends StatelessWidget {
  const EscalationPlaceholderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('الزرار الواحد')),
      body: const Center(child: Text('الزرار الواحد')),
    );
  }
}
