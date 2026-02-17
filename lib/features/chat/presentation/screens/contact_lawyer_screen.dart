import 'package:flutter/material.dart';

class ContactLawyerScreen extends StatelessWidget {
  const ContactLawyerScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Contact a Lawyer')),
      body: const Center(child: Text('Contact a Lawyer Screen')),
    );
  }
}