import 'package:flutter/material.dart';

import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import 'completed_screen.dart';
import 'home_screen.dart';

/// Combined My Reminders tab toggling between Active and Completed views.
class MyRemindersScreen extends StatefulWidget {
  const MyRemindersScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  State<MyRemindersScreen> createState() => _MyRemindersScreenState();
}

class _MyRemindersScreenState extends State<MyRemindersScreen> {
  bool _showCompleted = false;

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: SizedBox(
            width: double.infinity,
            child: SegmentedButton<bool>(
              segments: [
                ButtonSegment(
                  value: false,
                  icon: const Icon(Icons.notifications_active_outlined),
                  label: Text(
                    'Active (${widget.provider.activeReminders.length})',
                  ),
                ),
                ButtonSegment(
                  value: true,
                  icon: const Icon(Icons.check_circle_outline),
                  label: Text(
                    'Completed (${widget.provider.completedReminders.length})',
                  ),
                ),
              ],
              selected: {_showCompleted},
              onSelectionChanged: (selection) {
                setState(() => _showCompleted = selection.first);
              },
            ),
          ),
        ),
        Expanded(
          child: AnimatedSwitcher(
            duration: const Duration(milliseconds: 220),
            child: _showCompleted
                ? CompletedScreen(
                    key: const ValueKey('completed-tab'),
                    provider: widget.provider,
                  )
                : HomeScreen(
                    key: const ValueKey('active-tab'),
                    provider: widget.provider,
                  ),
          ),
        ),
      ],
    );
  }
}
