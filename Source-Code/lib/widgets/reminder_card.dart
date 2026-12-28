import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';

/// Rounded card widget displaying a single [Reminder] with smooth shadow.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    this.placeName,
    this.onToggle,
    this.onTap,
  });

  final Reminder reminder;
  final String? placeName;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isArrive = reminder.trigger == ReminderTrigger.arrive;
    final badgeColor = isArrive ? AppColors.arriveBadge : AppColors.leaveBadge;

    return Container(
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Material(
        color: Colors.transparent,
        borderRadius: AppRadius.card,
        child: InkWell(
          borderRadius: AppRadius.card,
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.sm,
            ),
            child: Row(
              children: [
                Checkbox(
                  value: reminder.isCompleted,
                  activeColor: colorScheme.primary,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(6),
                  ),
                  onChanged: (_) => onToggle?.call(),
                ),
                const SizedBox(width: AppSpacing.xs),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        reminder.title,
                        style: AppTextStyles.cardTitle(context)?.copyWith(
                          decoration: reminder.isCompleted
                              ? TextDecoration.lineThrough
                              : null,
                          color: reminder.isCompleted
                              ? colorScheme.onSurfaceVariant
                              : colorScheme.onSurface,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        placeName != null
                            ? '${reminder.trigger.label} · $placeName'
                            : reminder.category.label,
                        style: AppTextStyles.mutedCaption(context),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: AppSpacing.sm),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: AppSpacing.md,
                    vertical: AppSpacing.xs + 2,
                  ),
                  decoration: BoxDecoration(
                    color: badgeColor.withValues(
                      alpha: brightness == Brightness.dark ? 0.22 : 0.12,
                    ),
                    borderRadius: AppRadius.badge,
                  ),
                  child: Text(
                    reminder.trigger.label,
                    style: AppTextStyles.badgeLabel(
                      brightness == Brightness.dark
                          ? (isArrive
                              ? AppColors.primaryBlueLight
                              : AppColors.secondaryPurpleLight)
                          : badgeColor,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
