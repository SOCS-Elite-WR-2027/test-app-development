import 'package:flutter/material.dart';

import '../models/place.dart';
import '../providers/reminder_provider.dart';
import '../theme/app_spacing.dart';
import '../utils/date_formatter.dart';
import '../utils/reminder_filter.dart';
import '../widgets/empty_state.dart';
import '../widgets/reminder_actions.dart';
import '../widgets/reminder_card.dart';
import 'add_edit_reminder_screen.dart';

/// My Reminders tab with search and filters for status (All/Pending/Completed),
/// high priority, location, and date.
class MyRemindersScreen extends StatefulWidget {
  const MyRemindersScreen({super.key, required this.provider});

  final ReminderProvider provider;

  @override
  State<MyRemindersScreen> createState() => _MyRemindersScreenState();
}

class _MyRemindersScreenState extends State<MyRemindersScreen> {
  final _searchController = TextEditingController();

  String _query = '';
  ReminderStatusFilter _status = ReminderStatusFilter.all;
  bool _highPriorityOnly = false;
  String? _selectedPlaceId;
  DateTime? _selectedDate;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  bool get _hasActiveFilters =>
      _query.isNotEmpty ||
      _status != ReminderStatusFilter.all ||
      _highPriorityOnly ||
      _selectedPlaceId != null ||
      _selectedDate != null;

  void _clearAllFilters() {
    _searchController.clear();
    setState(() {
      _query = '';
      _status = ReminderStatusFilter.all;
      _highPriorityOnly = false;
      _selectedPlaceId = null;
      _selectedDate = null;
    });
  }

  Future<void> _pickLocationFilter(List<Place> places) async {
    final chosen = await showModalBottomSheet<String?>(
      context: context,
      showDragHandle: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
      ),
      builder: (sheetContext) {
        return SafeArea(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              AppSpacing.lg,
              0,
              AppSpacing.lg,
              AppSpacing.lg,
            ),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'Filter by Location',
                  style: Theme.of(sheetContext).textTheme.titleLarge,
                ),
                const SizedBox(height: AppSpacing.sm),
                ListTile(
                  leading: const Icon(Icons.clear_all_rounded),
                  title: const Text('All locations'),
                  onTap: () => Navigator.of(sheetContext).pop(''),
                ),
                if (places.isEmpty)
                  const Padding(
                    padding: EdgeInsets.all(AppSpacing.md),
                    child: Text('No saved locations yet.'),
                  )
                else
                  ...places.map(
                    (place) => ListTile(
                      leading: Icon(
                        _selectedPlaceId == place.id
                            ? Icons.radio_button_checked_rounded
                            : Icons.place_outlined,
                      ),
                      title: Text(place.name),
                      onTap: () => Navigator.of(sheetContext).pop(place.id),
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );

    if (chosen == null) return;
    setState(() {
      _selectedPlaceId = chosen.isEmpty ? null : chosen;
    });
  }

  Future<void> _pickDateFilter() async {
    final now = DateTime.now();
    final picked = await showDatePicker(
      context: context,
      initialDate: _selectedDate ?? now,
      firstDate: DateTime(now.year - 2),
      lastDate: DateTime(now.year + 5),
    );
    if (picked != null) {
      setState(() => _selectedDate = picked);
    }
  }

  @override
  Widget build(BuildContext context) {
    final allReminders = widget.provider.reminders;
    final places = widget.provider.places;

    if (allReminders.isEmpty) {
      return const EmptyState(
        icon: Icons.location_searching_outlined,
        title: 'No active reminders',
        subtitle: 'Tap + to add a reminder tied to a place you visit.',
      );
    }

    final filtered = ReminderFilter.apply(
      reminders: allReminders,
      places: places,
      query: _query,
      status: _status,
      highPriorityOnly: _highPriorityOnly,
      placeId: _selectedPlaceId,
      date: _selectedDate,
    );

    final selectedPlaceName =
        widget.provider.findPlaceById(_selectedPlaceId)?.name;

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
            controller: _searchController,
            decoration: InputDecoration(
              hintText: 'Search title, notes, or location...',
              prefixIcon: const Icon(Icons.search_rounded),
              isDense: true,
              suffixIcon: _query.isNotEmpty
                  ? IconButton(
                      tooltip: 'Clear search',
                      icon: const Icon(Icons.close_rounded),
                      onPressed: () {
                        _searchController.clear();
                        setState(() => _query = '');
                      },
                    )
                  : null,
            ),
            onChanged: (value) => setState(() => _query = value),
          ),
        ),
        SizedBox(
          height: 46,
          child: ListView(
            scrollDirection: Axis.horizontal,
            padding: const EdgeInsets.symmetric(horizontal: AppSpacing.lg),
            children: [
              ...ReminderStatusFilter.values.map(
                (status) => Padding(
                  padding: const EdgeInsets.only(right: AppSpacing.sm),
                  child: ChoiceChip(
                    label: Text(status.label),
                    selected: _status == status,
                    onSelected: (_) => setState(() => _status = status),
                  ),
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: FilterChip(
                  avatar: const Icon(Icons.flag_rounded, size: 16),
                  label: const Text('High Priority'),
                  selected: _highPriorityOnly,
                  onSelected: (selected) {
                    setState(() => _highPriorityOnly = selected);
                  },
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: FilterChip(
                  avatar: const Icon(Icons.place_outlined, size: 16),
                  label: Text(selectedPlaceName ?? 'Location'),
                  selected: _selectedPlaceId != null,
                  onSelected: (_) => _pickLocationFilter(places),
                  onDeleted: _selectedPlaceId != null
                      ? () => setState(() => _selectedPlaceId = null)
                      : null,
                ),
              ),
              Padding(
                padding: const EdgeInsets.only(right: AppSpacing.sm),
                child: FilterChip(
                  avatar: const Icon(Icons.calendar_today_rounded, size: 15),
                  label: Text(
                    _selectedDate != null
                        ? DateFormatter.formatShortDate(_selectedDate!)
                        : 'Date',
                  ),
                  selected: _selectedDate != null,
                  onSelected: (_) => _pickDateFilter(),
                  onDeleted: _selectedDate != null
                      ? () => setState(() => _selectedDate = null)
                      : null,
                ),
              ),
            ],
          ),
        ),
        Expanded(
          child: filtered.isEmpty
              ? EmptyState(
                  icon: Icons.filter_list_off_rounded,
                  title: 'No matching reminders',
                  subtitle: 'No reminders match your current search or filters.',
                  action: _hasActiveFilters
                      ? FilledButton.icon(
                          onPressed: _clearAllFilters,
                          icon: const Icon(Icons.refresh_rounded),
                          label: const Text('Clear Filters'),
                        )
                      : null,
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
                      onDelete: () => confirmAndDeleteReminder(
                        context,
                        widget.provider,
                        reminder,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute<void>(
                            builder: (_) => AddEditReminderScreen(
                              provider: widget.provider,
                              existingReminder: reminder,
                            ),
                          ),
                        );
                      },
                    );
                  },
                ),
        ),
      ],
    );
  }
}
