import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import 'add_edit_reminder_screen.dart';

/// Tab displaying completed reminders with toggle/restore and edit support.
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
      padding: AppSpacing.screenPadding,
      itemCount: completed.length,
      separatorBuilder: (_, _) => const SizedBox(height: AppSpacing.sm),
      itemBuilder: (context, index) {
        final reminder = completed[index];
        final place = provider.findPlaceById(reminder.placeId);
        return ReminderCard(
          reminder: reminder,
          placeName: place?.name,
          onToggle: () => toggleReminderWithFeedback(
            context,
            provider,
            reminder,
          ),
          onDelete: () => confirmAndDeleteReminder(
            context,
            provider,
            reminder,
          ),
          onTap: () {
            Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => AddEditReminderScreen(
                  provider: provider,
                  existingReminder: reminder,
                ),
              ),
            );
          },
        );
      },
    );
  }
}
