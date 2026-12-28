import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';

/// Attractive rounded card displaying reminder title, location, date, time,
/// priority, and completion status.
class ReminderCard extends StatelessWidget {
  const ReminderCard({
    super.key,
    required this.reminder,
    this.placeName,
    this.onToggle,
    this.onTap,
    this.onDelete,
  });

  final Reminder reminder;
  final String? placeName;
  final VoidCallback? onToggle;
  final VoidCallback? onTap;
  final VoidCallback? onDelete;

  Color _priorityColor(ReminderPriority priority) {
    switch (priority) {
      case ReminderPriority.low:
        return AppColors.success;
      case ReminderPriority.medium:
        return AppColors.warning;
      case ReminderPriority.high:
        return AppColors.danger;
    }
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;
    final isDark = brightness == Brightness.dark;
    final isArrive = reminder.trigger == ReminderTrigger.arrive;
    final triggerColor = isArrive ? AppColors.arriveBadge : AppColors.leaveBadge;
    final priorityColor = _priorityColor(reminder.priority);
    final statusColor =
        reminder.isCompleted ? AppColors.success : colorScheme.primary;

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
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: onTap,
          child: IntrinsicHeight(
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                // Left priority accent bar
                Container(
                  width: 5,
                  color: priorityColor,
                ),
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(
                      AppSpacing.sm,
                      AppSpacing.md,
                      AppSpacing.md,
                      AppSpacing.md,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Checkbox(
                              value: reminder.isCompleted,
                              activeColor: AppColors.success,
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
                                  const SizedBox(height: 2),
                                  Text(
                                    reminder.title,
                                    style: AppTextStyles.cardTitle(context)
                                        ?.copyWith(
                                      decoration: reminder.isCompleted
                                          ? TextDecoration.lineThrough
                                          : null,
                                      color: reminder.isCompleted
                                          ? colorScheme.onSurfaceVariant
                                          : colorScheme.onSurface,
                                    ),
                                  ),
                                  if (reminder.notes.trim().isNotEmpty) ...[
                                    const SizedBox(height: 2),
                                    Text(
                                      reminder.notes.trim(),
                                      maxLines: 2,
                                      overflow: TextOverflow.ellipsis,
                                      style: AppTextStyles.mutedCaption(context),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(width: AppSpacing.sm),
                            _StatusPill(
                              label: reminder.isCompleted ? 'Done' : 'Active',
                              color: statusColor,
                              isDark: isDark,
                            ),
                            if (onTap != null || onToggle != null || onDelete != null)
                              PopupMenuButton<String>(
                                tooltip: 'Reminder actions',
                                icon: Icon(
                                  Icons.more_vert_rounded,
                                  size: 20,
                                  color: colorScheme.onSurfaceVariant,
                                ),
                                onSelected: (action) {
                                  if (action == 'edit') {
                                    onTap?.call();
                                  } else if (action == 'toggle') {
                                    onToggle?.call();
                                  } else if (action == 'delete') {
                                    onDelete?.call();
                                  }
                                },
                                itemBuilder: (context) => [
                                  if (onTap != null)
                                    const PopupMenuItem(
                                      value: 'edit',
                                      child: ListTile(
                                        dense: true,
                                        leading: Icon(Icons.edit_outlined),
                                        title: Text('Edit'),
                                      ),
                                    ),
                                  if (onToggle != null)
                                    PopupMenuItem(
                                      value: 'toggle',
                                      child: ListTile(
                                        dense: true,
                                        leading: Icon(
                                          reminder.isCompleted
                                              ? Icons.restore_rounded
                                              : Icons.check_circle_outline,
                                        ),
                                        title: Text(
                                          reminder.isCompleted
                                              ? 'Restore'
                                              : 'Complete',
                                        ),
                                      ),
                                    ),
                                  if (onDelete != null)
                                    const PopupMenuItem(
                                      value: 'delete',
                                      child: ListTile(
                                        dense: true,
                                        leading: Icon(
                                          Icons.delete_outline_rounded,
                                          color: AppColors.danger,
                                        ),
                                        title: Text(
                                          'Delete',
                                          style: TextStyle(
                                            color: AppColors.danger,
                                          ),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                          ],
                        ),
                        const SizedBox(height: AppSpacing.sm),
                        Padding(
                          padding: const EdgeInsets.only(left: AppSpacing.sm),
                          child: Wrap(
                            spacing: AppSpacing.sm,
                            runSpacing: AppSpacing.xs,
                            children: [
                              _MetaChip(
                                icon: reminder.category.icon,
                                label: reminder.category.label,
                                color: reminder.category.color,
                                isDark: isDark,
                              ),
                              _MetaChip(
                                icon: Icons.place_outlined,
                                label: placeName != null
                                    ? '${reminder.trigger.label} · $placeName (${reminder.radiusMeters.toInt()} m)'
                                    : reminder.category.label,
                                color: triggerColor,
                                isDark: isDark,
                              ),
                              if (reminder.scheduledAt != null) ...[
                                _MetaChip(
                                  icon: Icons.calendar_today_rounded,
                                  label: DateFormatter.formatShortDate(
                                    reminder.scheduledAt!,
                                  ),
                                  color: colorScheme.onSurfaceVariant,
                                  isDark: isDark,
                                  neutral: true,
                                ),
                                _MetaChip(
                                  icon: Icons.access_time_rounded,
                                  label: DateFormatter.formatTime(
                                    reminder.scheduledAt!,
                                  ),
                                  color: colorScheme.onSurfaceVariant,
                                  isDark: isDark,
                                  neutral: true,
                                ),
                              ],
                              _MetaChip(
                                icon: Icons.flag_rounded,
                                label: reminder.priority.label,
                                color: priorityColor,
                                isDark: isDark,
                              ),
                            ],
                          ),
                        ),
                      ],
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

class _StatusPill extends StatelessWidget {
  const _StatusPill({
    required this.label,
    required this.color,
    required this.isDark,
  });

  final String label;
  final Color color;
  final bool isDark;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm + 2,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: isDark ? 0.22 : 0.12),
        borderRadius: AppRadius.badge,
      ),
      child: Text(
        label,
        style: AppTextStyles.badgeLabel(color).copyWith(fontSize: 11),
      ),
    );
  }
}

class _MetaChip extends StatelessWidget {
  const _MetaChip({
    required this.icon,
    required this.label,
    required this.color,
    required this.isDark,
    this.neutral = false,
  });

  final IconData icon;
  final String label;
  final Color color;
  final bool isDark;
  final bool neutral;

  @override
  Widget build(BuildContext context) {
    final bg = neutral
        ? Theme.of(context).colorScheme.surfaceContainerHighest.withValues(
              alpha: 0.6,
            )
        : color.withValues(alpha: isDark ? 0.2 : 0.1);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.sm,
        vertical: AppSpacing.xs,
      ),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: AppRadius.badge,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 13, color: color),
          const SizedBox(width: 4),
          Text(
            label,
            style: TextStyle(
              fontSize: 11,
              fontWeight: FontWeight.w600,
              color: color,
            ),
          ),
        ],
      ),
    );
  }
}
