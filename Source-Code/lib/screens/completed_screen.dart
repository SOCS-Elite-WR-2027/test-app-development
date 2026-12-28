import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';

/// Tab displaying completed reminders with toggle/restore support.
class CompletedScreen extends StatelessWidget {
  const CompletedScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final completed = provider.completedReminders;
    if (completed.isEmpty) {
      return const EmptyState(
        icon: Icons.check_circle_outline,
        title: 'Nothing completed yet',
        subtitle: 'Reminders you mark done will be archived here.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: completed.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final reminder = completed[index];
        final place = provider.findPlaceById(reminder.placeId);
        return ReminderCard(
          reminder: reminder,
          placeName: place?.name,
          onToggle: () => provider.toggleReminderCompleted(reminder.id),
        );
      },
    );
  }
}
