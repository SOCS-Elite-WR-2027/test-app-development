import 'package:flutter/material.dart';

import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';

/// Shared Reminders section for collaborative location-based reminders.
class SharedRemindersScreen extends StatelessWidget {
  const SharedRemindersScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          padding: AppSpacing.cardPadding,
          decoration: BoxDecoration(
            color: colorScheme.surface,
            borderRadius: AppRadius.card,
            border: Border.all(color: colorScheme.outlineVariant),
            boxShadow: AppShadows.card(brightness),
          ),
          child: Row(
            children: [
              CircleAvatar(
                backgroundColor: colorScheme.secondaryContainer,
                child: Icon(
                  Icons.group_add_rounded,
                  color: colorScheme.secondary,
                ),
              ),
              const SizedBox(width: AppSpacing.md),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Shared with family & teams',
                      style: AppTextStyles.cardTitle(context),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      'Coordinate errands and arrival alerts together.',
                      style: AppTextStyles.mutedCaption(context),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.lg),
        const EmptyState(
          icon: Icons.people_outline_rounded,
          title: 'No shared reminders yet',
          subtitle:
              'When you share a place reminder with someone, it will appear here.',
        ),
      ],
    );
  }
}
