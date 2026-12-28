import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_card.dart';

/// Overview dashboard with summary stats and upcoming active reminders.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.provider,
    this.onCreateReminder,
  });

  final ReminderProvider provider;
  final VoidCallback? onCreateReminder;

  @override
  Widget build(BuildContext context) {
    final brightness = Theme.of(context).brightness;
    final active = provider.activeReminders;
    final completed = provider.completedReminders;
    final places = provider.places;

    return ListView(
      padding: AppSpacing.screenPadding,
      children: [
        Container(
          padding: const EdgeInsets.all(AppSpacing.xl),
          decoration: BoxDecoration(
            gradient: brightness == Brightness.dark
                ? AppColors.brandGradientDark
                : AppColors.brandGradient,
            borderRadius: BorderRadius.circular(AppRadius.xl),
            boxShadow: AppShadows.floating(brightness),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Welcome back',
                style: TextStyle(
                  fontSize: 13,
                  fontWeight: FontWeight.w500,
                  color: Color(0xFFE0E7FF),
                ),
              ),
              const SizedBox(height: AppSpacing.xs),
              const Text(
                'Stay right on time, everywhere.',
                style: TextStyle(
                  fontSize: 21,
                  fontWeight: FontWeight.w800,
                  color: Colors.white,
                  letterSpacing: -0.4,
                  height: 1.2,
                ),
              ),
              const SizedBox(height: AppSpacing.lg),
              Row(
                children: [
                  _HeroStat(label: 'Active', value: '${active.length}'),
                  const SizedBox(width: AppSpacing.md),
                  _HeroStat(label: 'Places', value: '${places.length}'),
                  const SizedBox(width: AppSpacing.md),
                  _HeroStat(label: 'Done', value: '${completed.length}'),
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: AppSpacing.xxl),
        Text('Upcoming Reminders', style: AppTextStyles.sectionTitle(context)),
        const SizedBox(height: AppSpacing.sm),
        if (active.isEmpty)
          EmptyState(
            icon: Icons.location_searching_rounded,
            title: 'You are all caught up',
            subtitle:
                'Add a location reminder to get notified when you arrive or leave.',
            action: onCreateReminder == null
                ? null
                : FilledButton.icon(
                    onPressed: onCreateReminder,
                    icon: const Icon(Icons.add_rounded),
                    label: const Text('New Reminder'),
                  ),
          )
        else
          ...active.take(3).map(
                (reminder) => Padding(
                  padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                  child: ReminderCard(
                    reminder: reminder,
                    placeName: provider.findPlaceById(reminder.placeId)?.name,
                    onToggle: () => provider.toggleReminderCompleted(reminder.id),
                  ),
                ),
              ),
      ],
    );
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({required this.label, required this.value});

  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: AppSpacing.md,
          vertical: AppSpacing.sm + 2,
        ),
        decoration: BoxDecoration(
          color: Colors.white.withValues(alpha: 0.16),
          borderRadius: BorderRadius.circular(AppRadius.md),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              value,
              style: const TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.w800,
                color: Colors.white,
              ),
            ),
            Text(
              label,
              style: const TextStyle(
                fontSize: 12,
                color: Color(0xFFE0E7FF),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
