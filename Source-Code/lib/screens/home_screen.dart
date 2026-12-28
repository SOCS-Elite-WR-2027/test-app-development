import 'package:flutter/material.dart';

import '../models/reminder.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import 'add_edit_reminder_screen.dart';

/// Primary tab displaying active location-based reminders with search & priority filter.
class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  String _query = '';
  ReminderPriority? _priorityFilter;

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
    final active = widget.provider.activeReminders;
    if (active.isEmpty) {
      return const EmptyState(
        icon: Icons.location_searching_outlined,
        title: 'No active reminders',
        subtitle: 'Tap + to add a reminder tied to a place you visit.',
      );
    }

    final filtered = active.where((reminder) {
      if (_priorityFilter != null && reminder.priority != _priorityFilter) {
        return false;
      }
      if (_query.isEmpty) return true;
      final placeName =
          widget.provider.findPlaceById(reminder.placeId)?.name.toLowerCase() ??
              '';
      return reminder.title.toLowerCase().contains(_query) ||
          placeName.contains(_query);
    }).toList();

    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            AppSpacing.lg,
            AppSpacing.sm,
            AppSpacing.lg,
            AppSpacing.xs,
          ),
          child: TextField(
            decoration: const InputDecoration(
              hintText: 'Search reminders or places...',
              prefixIcon: Icon(Icons.search_rounded),
              isDense: true,
            ),
            onChanged: (value) {
              setState(() => _query = value.trim().toLowerCase());
            },
          ),
        ),
        SizedBox(
          height: 44,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: ChoiceChip(
                  label: const Text('All'),
                  selected: _priorityFilter == null,
                  onSelected: (_) => setState(() => _priorityFilter = null),
                ),
              ),
              ...ReminderPriority.values.map(
                (priority) => Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(priority.label),
                    selected: _priorityFilter == priority,
                    onSelected: (_) {
                      setState(() {
                        _priorityFilter =
                            _priorityFilter == priority ? null : priority;
                      });
                    },
                  ),
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? const EmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: 'No matching reminders',
                  subtitle: 'Try clearing your search or priority filter.',
                )
              : ListView.separated(
                  padding: AppSpacing.screenPadding,
                  itemCount: filtered.length,
                  separatorBuilder: (_, _) =>
                      const SizedBox(height: AppSpacing.sm),
                  itemBuilder: (context, index) {
                    final reminder = filtered[index];
                    final place =
                        widget.provider.findPlaceById(reminder.placeId);
                    return ReminderCard(
                      reminder: reminder,
                      placeName: place?.name,
                      onToggle: () => toggleReminderWithFeedback(
                        context,
                        widget.provider,
                        reminder,
                      ),
                      onTap: () => _openEdit(reminder),
                      onDelete: () => confirmAndDeleteReminder(
                        context,
                        widget.provider,
                        reminder,
                      ),
                    );
                  },
                ),
        ),
      ],
    );
  }
}
