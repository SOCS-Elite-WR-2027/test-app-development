import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';

/// Primary tab displaying active location-based reminders.
class HomeScreen extends StatelessWidget {
  const HomeScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final active = provider.activeReminders;
    if (active.isEmpty) {
      return const EmptyState(
        icon: Icons.location_searching_outlined,
        title: 'No active reminders',
        subtitle: 'Tap + to add a reminder tied to a place you visit.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: active.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final reminder = active[index];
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
