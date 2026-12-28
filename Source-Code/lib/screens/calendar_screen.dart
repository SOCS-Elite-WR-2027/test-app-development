import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import '../theme/app_text_styles.dart';
import '../utils/date_formatter.dart';
import '../utils/reminder_filter.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import 'add_edit_reminder_screen.dart';

/// Calendar screen displaying reminders by selected date with view, add,
/// and edit support.
class CalendarScreen extends StatefulWidget {
  const CalendarScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  State<CalendarScreen> createState() => _CalendarScreenState();
}

class _CalendarScreenState extends State<CalendarScreen> {
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  void _openAddForSelectedDate() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditReminderScreen(
          provider: widget.provider,
          initialDate: _selectedDate,
        ),
      ),
    );
  }

  void _openEdit(Reminder reminder) {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => AddEditReminderScreen(
          provider: widget.provider,
          existingReminder: reminder,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;
    final brightness = Theme.of(context).brightness;

    return ListenableBuilder(
      listenable: widget.provider,
      builder: (context, _) {
        final dayReminders = ReminderFilter.apply(
          reminders: widget.provider.reminders,
          places: widget.provider.places,
          date: _selectedDate,
        );

        return Scaffold(
          appBar: AppBar(title: const Text('Calendar')),
          floatingActionButton: FloatingActionButton.extended(
            onPressed: _openAddForSelectedDate,
            icon: const Icon(Icons.add_rounded),
            label: const Text('Add'),
          ),
          body: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 760),
              child: ListView(
                padding: AppSpacing.screenPadding,
                children: [
                  Container(
                    decoration: BoxDecoration(
                      color: colorScheme.surface,
                      borderRadius: AppRadius.card,
                      border: Border.all(color: colorScheme.outlineVariant),
                      boxShadow: AppShadows.card(brightness),
                    ),
                    child: CalendarDatePicker(
                      initialDate: _selectedDate,
                      firstDate: DateTime(_selectedDate.year - 2),
                      lastDate: DateTime(_selectedDate.year + 5),
                      onDateChanged: (date) {
                        setState(() {
                          _selectedDate = DateTime(
                            date.year,
                            date.month,
                            date.day,
                          );
                        });
                      },
                    ),
                  ),
                  const SizedBox(height: AppSpacing.xl),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Expanded(
                        child: Text(
                          DateFormatter.formatFullDate(_selectedDate),
                          style: AppTextStyles.sectionTitle(context),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: AppSpacing.md,
                          vertical: AppSpacing.xs,
                        ),
                        decoration: BoxDecoration(
                          color: colorScheme.secondaryContainer,
                          borderRadius: AppRadius.badge,
                        ),
                        child: Text(
                          '${dayReminders.length} reminder${dayReminders.length == 1 ? '' : 's'}',
                          style: AppTextStyles.badgeLabel(
                            colorScheme.onSecondaryContainer,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: AppSpacing.md),
                  if (dayReminders.isEmpty)
                    EmptyState(
                      icon: Icons.event_available_rounded,
                      title: 'No reminders on this date',
                      subtitle:
                          'Tap Add to schedule a location reminder for ${DateFormatter.formatShortDate(_selectedDate)}.',
                      action: FilledButton.icon(
                        onPressed: _openAddForSelectedDate,
                        icon: const Icon(Icons.add_rounded),
                        label: const Text('Add Reminder'),
                      ),
                    )
                  else
                    ...dayReminders.map(
                      (reminder) => Padding(
                        padding: const EdgeInsets.only(bottom: AppSpacing.sm),
                        child: ReminderCard(
                          reminder: reminder,
                          placeName: widget.provider
                              .findPlaceById(reminder.placeId)
                              ?.name,
                          onToggle: () => toggleReminderWithFeedback(
                            context,
                            widget.provider,
                            reminder,
                          ),
                          onDelete: () => confirmAndDeleteReminder(
                            context,
                            widget.provider,
                            reminder,
                          ),
                          onTap: () => _openEdit(reminder),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        );
      },
    );
  }
}
