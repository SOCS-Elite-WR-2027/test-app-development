import 'package:flutter/material.dart';

/// Form screen placeholder for creating or editing a location reminder.
class AddEditReminderScreen extends StatelessWidget {
  const AddEditReminderScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('New Reminder')),
      body: const Padding(
        padding: EdgeInsets.all(16),
        child: Text(
          'Reminder creation form will be implemented in Milestone M4.',
        ),
      ),
    );
  }
}
