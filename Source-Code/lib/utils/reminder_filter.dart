import '../models/place.dart';
import '../models/reminder.dart';

/// Status filter options for reminder lists.
enum ReminderStatusFilter {
  all,
  pending,
  completed;

  String get label {
    switch (this) {
      case ReminderStatusFilter.all:
        return 'All';
      case ReminderStatusFilter.pending:
        return 'Pending';
      case ReminderStatusFilter.completed:
        return 'Completed';
    }
  }
}

/// Pure filtering helper for reminders by search query, status, priority,
/// location, and scheduled date.
class ReminderFilter {
  ReminderFilter._();

  static List<Reminder> apply({
    required List<Reminder> reminders,
    required List<Place> places,
    String query = '',
    ReminderStatusFilter status = ReminderStatusFilter.all,
    bool highPriorityOnly = false,
    String? placeId,
    DateTime? date,
  }) {
    final normalizedQuery = query.trim().toLowerCase();
    final placeNamesById = {
      for (final place in places) place.id: place.name.toLowerCase(),
    };

    return reminders.where((reminder) {
      // Status filter
      if (status == ReminderStatusFilter.pending && reminder.isCompleted) {
        return false;
      }
      if (status == ReminderStatusFilter.completed && !reminder.isCompleted) {
        return false;
      }

      // High priority filter
      if (highPriorityOnly && reminder.priority != ReminderPriority.high) {
        return false;
      }

      // Location filter
      if (placeId != null && reminder.placeId != placeId) {
        return false;
      }

      // Date filter (matches calendar day)
      if (date != null) {
        final scheduled = reminder.scheduledAt;
        if (scheduled == null) return false;
        final sameDay = scheduled.year == date.year &&
            scheduled.month == date.month &&
            scheduled.day == date.day;
        if (!sameDay) return false;
      }

      // Search query (title, notes, or place name)
      if (normalizedQuery.isNotEmpty) {
        final placeName = placeNamesById[reminder.placeId] ?? '';
        final matchesTitle =
            reminder.title.toLowerCase().contains(normalizedQuery);
        final matchesNotes =
            reminder.notes.toLowerCase().contains(normalizedQuery);
        final matchesPlace = placeName.contains(normalizedQuery);
        if (!matchesTitle && !matchesNotes && !matchesPlace) {
          return false;
        }
      }

      return true;
    }).toList();
  }
}
