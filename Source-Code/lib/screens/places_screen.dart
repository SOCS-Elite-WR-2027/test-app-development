import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../widgets/empty_state.dart';
import '../widgets/place_card.dart';

/// Tab displaying saved places that reminders can trigger around.
class PlacesScreen extends StatelessWidget {
  const PlacesScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  Widget build(BuildContext context) {
    final places = provider.places;
    if (places.isEmpty) {
      return const EmptyState(
        icon: Icons.place_outlined,
        title: 'No saved places yet',
        subtitle: 'Saved places will appear here for Arrive/Leave reminders.',
      );
    }

    return ListView.separated(
      padding: const EdgeInsets.all(16),
      itemCount: places.length,
      separatorBuilder: (_, _) => const SizedBox(height: 8),
      itemBuilder: (context, index) {
        final place = places[index];
        final count = provider.activeReminders
            .where((r) => r.placeId == place.id)
            .length;
        return PlaceCard(place: place, reminderCount: count);
      },
    );
  }
}
