import 'package:flutter/material.dart';

import '../providers/auth_provider.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_colors.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import 'add_edit_reminder_screen.dart';

/// Responsive overview dashboard with welcome message, current date,
/// location status, reminder statistics, quick actions, and upcoming reminders.
class DashboardScreen extends StatelessWidget {
  const DashboardScreen({
    super.key,
    required this.provider,
    this.authProvider,
    this.onCreateReminder,
    this.onNavigateToTab,
  });

  final ReminderProvider provider;
  final AuthProvider? authProvider;
  final VoidCallback? onCreateReminder;
  final ValueChanged<int>? onNavigateToTab;

  String _greeting(DateTime now) {
    final hour = now.hour;
    if (hour < 12) return 'Good morning';
    if (hour < 17) return 'Good afternoon';
    return 'Good evening';
  }

  @override
  Widget build(BuildContext context) {
    final now = DateTime.now();
    final brightness = Theme.of(context).brightness;
    final colorScheme = Theme.of(context).colorScheme;
    final active = provider.activeReminders;
    final completed = provider.completedReminders;
    final places = provider.places;
    final total = active.length + completed.length;
    final completionRate = total == 0 ? 0 : ((completed.length / total) * 100).round();
    final userName = authProvider?.currentUser?.displayName.split(' ').first;
    final simEnabled = provider.settings.geofenceSimulationEnabled;
    final alertsEnabled = provider.settings.pushAlertsEnabled;

    return LayoutBuilder(
      builder: (context, constraints) {
        final isWide = constraints.maxWidth >= 680;
        final statColumns = isWide ? 4 : 2;
        final actionColumns = isWide ? 4 : 2;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 960),
            child: ListView(
              padding: AppSpacing.screenPadding,
              children: [
                // Hero welcome banner with date & location status badge
                Container(
                  padding: EdgeInsets.all(
                    isWide ? AppSpacing.xxl : AppSpacing.xl,
                  ),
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
                      Wrap(
                        spacing: AppSpacing.sm,
                        runSpacing: AppSpacing.xs,
                        alignment: WrapAlignment.spaceBetween,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        children: [
                          Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              const Icon(
                                Icons.calendar_today_rounded,
                                size: 14,
                                color: Color(0xFFE0E7FF),
                              ),
                              const SizedBox(width: 6),
                              Text(
                                DateFormatter.formatFullDate(now),
                                style: const TextStyle(
                                  fontSize: 13,
                                  fontWeight: FontWeight.w500,
                                  color: Color(0xFFE0E7FF),
                                ),
                              ),
                            ],
                          ),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: AppSpacing.md,
                              vertical: AppSpacing.xs,
                            ),
                            decoration: BoxDecoration(
                              color: Colors.white.withValues(alpha: 0.18),
                              borderRadius: AppRadius.badge,
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  alertsEnabled
                                      ? Icons.my_location_rounded
                                      : Icons.location_off_outlined,
                                  size: 13,
                                  color: Colors.white,
                                ),
                                const SizedBox(width: 5),
                                Text(
                                  alertsEnabled
                                      ? (simEnabled
                                          ? 'Location Sim Active'
                                          : 'Location Ready')
                                      : 'Location Paused',
                                  style: const TextStyle(
                                    fontSize: 11,
                                    fontWeight: FontWeight.w600,
                                    color: Colors.white,
                                  ),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: AppSpacing.md),
                      Text(
                        userName != null && userName.isNotEmpty
                            ? '${_greeting(now)}, $userName!'
                            : '${_greeting(now)}!',
                        style: const TextStyle(
                          fontSize: 25,
                          fontWeight: FontWeight.w800,
                          color: Colors.white,
                          letterSpacing: -0.5,
                          height: 1.2,
                        ),
                      ),
                      const SizedBox(height: AppSpacing.xs),
                      Text(
                        active.isEmpty
                            ? 'No active place alerts right now. Create one to stay ahead.'
                            : 'You have ${active.length} active reminder${active.length == 1 ? '' : 's'} across ${places.length} saved place${places.length == 1 ? '' : 's'}.',
                        style: const TextStyle(
                          fontSize: 14,
                          height: 1.4,
                          color: Color(0xFFE0E7FF),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xl),

                // Location status card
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
                      Container(
                        width: 44,
                        height: 44,
                        decoration: BoxDecoration(
                          color: (alertsEnabled
                                  ? AppColors.success
                                  : AppColors.warning)
                              .withValues(alpha: brightness == Brightness.dark ? 0.22 : 0.12),
                          borderRadius: BorderRadius.circular(AppRadius.md),
                        ),
                        child: Icon(
                          alertsEnabled
                              ? Icons.gps_fixed_rounded
                              : Icons.gps_off_rounded,
                          color: alertsEnabled
                              ? AppColors.success
                              : AppColors.warning,
                        ),
                      ),
                      const SizedBox(width: AppSpacing.md),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'Location Status',
                              style: AppTextStyles.cardTitle(context),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              alertsEnabled
                                  ? 'Monitoring ${places.length} place${places.length == 1 ? '' : 's'} · ${provider.settings.defaultRadiusMeters.toInt()} m default radius'
                                  : 'Location alerts are turned off in Profile',
                              style: AppTextStyles.mutedCaption(context),
                            ),
                          ],
                        ),
                      ),
                      if (onNavigateToTab != null)
                        TextButton(
                          onPressed: () => onNavigateToTab!(2),
                          child: const Text('Map'),
                        ),
                    ],
                  ),
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Reminder statistics grid
                Text(
                  'Reminder Statistics',
                  style: AppTextStyles.sectionTitle(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ResponsiveGrid(
                  columns: statColumns,
                  spacing: AppSpacing.md,
                  children: [
                    _StatCard(
                      icon: Icons.notifications_active_rounded,
                      iconColor: AppColors.primaryBlue,
                      label: 'Active',
                      value: '${active.length}',
                    ),
                    _StatCard(
                      icon: Icons.place_rounded,
                      iconColor: AppColors.secondaryPurple,
                      label: 'Places',
                      value: '${places.length}',
                    ),
                    _StatCard(
                      icon: Icons.check_circle_rounded,
                      iconColor: AppColors.success,
                      label: 'Completed',
                      value: '${completed.length}',
                    ),
                    _StatCard(
                      icon: Icons.trending_up_rounded,
                      iconColor: AppColors.accentIndigo,
                      label: 'Done Rate',
                      value: '$completionRate%',
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Quick actions grid
                Text(
                  'Quick Actions',
                  style: AppTextStyles.sectionTitle(context),
                ),
                const SizedBox(height: AppSpacing.sm),
                _ResponsiveGrid(
                  columns: actionColumns,
                  spacing: AppSpacing.md,
                  children: [
                    _QuickActionTile(
                      icon: Icons.add_alert_rounded,
                      label: 'New Reminder',
                      color: AppColors.primaryBlue,
                      onTap: onCreateReminder,
                    ),
                    _QuickActionTile(
                      icon: Icons.list_alt_rounded,
                      label: 'My Reminders',
                      color: AppColors.accentIndigo,
                      onTap: onNavigateToTab == null
                          ? null
                          : () => onNavigateToTab!(1),
                    ),
                    _QuickActionTile(
                      icon: Icons.map_rounded,
                      label: 'Open Map',
                      color: AppColors.secondaryPurple,
                      onTap: onNavigateToTab == null
                          ? null
                          : () => onNavigateToTab!(2),
                    ),
                    _QuickActionTile(
                      icon: Icons.group_rounded,
                      label: 'Shared',
                      color: const Color(0xFF0EA5E9),
                      onTap: onNavigateToTab == null
                          ? null
                          : () => onNavigateToTab!(3),
                    ),
                  ],
                ),
                const SizedBox(height: AppSpacing.xxl),

                // Upcoming reminders preview
                Text(
                  'Upcoming Reminders',
                  style: AppTextStyles.sectionTitle(context),
                ),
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
                            placeName:
                                provider.findPlaceById(reminder.placeId)?.name,
                            onToggle: () => toggleReminderWithFeedback(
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
                            onDelete: () => confirmAndDeleteReminder(
                              context,
                              provider,
                              reminder,
                            ),
                          ),
                        ),
                      ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _ResponsiveGrid extends StatelessWidget {
  const _ResponsiveGrid({
    required this.columns,
    required this.spacing,
    required this.children,
  });

  final int columns;
  final double spacing;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final rows = <Widget>[];
    for (var i = 0; i < children.length; i += columns) {
      final rowChildren = <Widget>[];
      for (var j = 0; j < columns; j++) {
        if (j > 0) rowChildren.add(SizedBox(width: spacing));
        final index = i + j;
        rowChildren.add(
          Expanded(
            child: index < children.length
                ? children[index]
                : const SizedBox.shrink(),
          ),
        );
      }
      if (rows.isNotEmpty) rows.add(SizedBox(height: spacing));
      rows.add(Row(children: rowChildren));
    }
    return Column(children: rows);
  }
}

class _StatCard extends StatelessWidget {
  const _StatCard({
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
  });

  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return Container(
      padding: const EdgeInsets.all(AppSpacing.lg),
      decoration: BoxDecoration(
        color: colorScheme.surface,
        borderRadius: AppRadius.card,
        border: Border.all(color: colorScheme.outlineVariant),
        boxShadow: AppShadows.card(brightness),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            width: 36,
            height: 36,
            decoration: BoxDecoration(
              color: iconColor.withValues(
                alpha: brightness == Brightness.dark ? 0.22 : 0.12,
              ),
              borderRadius: BorderRadius.circular(AppRadius.sm),
            ),
            child: Icon(icon, size: 20, color: iconColor),
          ),
          const SizedBox(height: AppSpacing.md),
          Text(
            value,
            style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
          ),
          Text(label, style: AppTextStyles.mutedCaption(context)),
        ],
      ),
    );
  }
}

class _QuickActionTile extends StatelessWidget {
  const _QuickActionTile({
    required this.icon,
    required this.label,
    required this.color,
    this.onTap,
  });

  final IconData icon;
  final String label;
  final Color color;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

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
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: AppSpacing.md,
              vertical: AppSpacing.lg,
            ),
            child: Row(
              children: [
                Container(
                  width: 36,
                  height: 36,
                  decoration: BoxDecoration(
                    color: color.withValues(
                      alpha: brightness == Brightness.dark ? 0.22 : 0.12,
                    ),
                    borderRadius: BorderRadius.circular(AppRadius.sm),
                  ),
                  child: Icon(icon, size: 20, color: color),
                ),
                const SizedBox(width: AppSpacing.sm),
                Expanded(
                  child: Text(
                    label,
                    style: AppTextStyles.cardTitle(context)?.copyWith(
                      fontSize: 13,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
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
