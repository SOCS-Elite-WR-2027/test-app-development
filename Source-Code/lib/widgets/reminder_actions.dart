import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';

/// Shows a confirmation dialog before deleting [reminder].
/// Returns `true` if the reminder was deleted.
Future<bool> confirmAndDeleteReminder(
  BuildContext context,
  ReminderProvider provider,
  Reminder reminder,
) async {
  final confirmed = await showDialog<bool>(
    context: context,
    builder: (dialogContext) => AlertDialog(
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(AppRadius.xl),
      ),
      title: const Text('Delete reminder?'),
      content: Text(
        'Are you sure you want to delete "${reminder.title}"? This action cannot be undone.',
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.of(dialogContext).pop(false),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: () => Navigator.of(dialogContext).pop(true),
          style: FilledButton.styleFrom(backgroundColor: AppColors.danger),
          child: const Text('Delete'),
        ),
      ],
    ),
  );

  if (confirmed != true) return false;
  await provider.deleteReminder(reminder.id);
  if (context.mounted) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text('Deleted "${reminder.title}".')),
    );
  }
  return true;
}

/// Toggles [reminder] between active and completed with an Undo snackbar.
Future<void> toggleReminderWithFeedback(
  BuildContext context,
  ReminderProvider provider,
  Reminder reminder,
) async {
  final wasCompleted = reminder.isCompleted;
  await provider.toggleReminderCompleted(reminder.id);
  if (!context.mounted) return;
  ScaffoldMessenger.of(context).showSnackBar(
    SnackBar(
      content: Text(
        wasCompleted ? 'Reminder restored.' : 'Reminder marked as completed.',
      ),
      action: SnackBarAction(
        label: 'Undo',
        onPressed: () => provider.toggleReminderCompleted(reminder.id),
      ),
    ),
  );
}
