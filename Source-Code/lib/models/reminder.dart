/// Whether a reminder triggers when arriving at or leaving a place.
enum ReminderTrigger {
  arrive,
  leave;

  String get label => this == ReminderTrigger.arrive ? 'Arrive' : 'Leave';
}

/// Logical grouping for filtering and organizing reminders.
enum ReminderCategory {
  errands,
  work,
  home,
  personal,
  other;

  String get label {
    switch (this) {
      case ReminderCategory.errands:
        return 'Errands';
      case ReminderCategory.work:
        return 'Work';
      case ReminderCategory.home:
        return 'Home';
      case ReminderCategory.personal:
        return 'Personal';
      case ReminderCategory.other:
        return 'Other';
    }
  }
}

/// A single location-based reminder.
class Reminder {
  const Reminder({
    required this.id,
    required this.title,
    this.notes = '',
    this.placeId,
    this.trigger = ReminderTrigger.arrive,
    this.category = ReminderCategory.errands,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final String? placeId;
  final ReminderTrigger trigger;
  final ReminderCategory category;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;

  Reminder copyWith({
    String? id,
    String? title,
    String? notes,
    String? placeId,
    ReminderTrigger? trigger,
    ReminderCategory? category,
    bool? isCompleted,
    DateTime? createdAt,
    DateTime? completedAt,
    bool clearCompletedAt = false,
  }) {
    return Reminder(
      id: id ?? this.id,
      title: title ?? this.title,
      notes: notes ?? this.notes,
      placeId: placeId ?? this.placeId,
      trigger: trigger ?? this.trigger,
      category: category ?? this.category,
      isCompleted: isCompleted ?? this.isCompleted,
      createdAt: createdAt ?? this.createdAt,
      completedAt: clearCompletedAt ? null : (completedAt ?? this.completedAt),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'title': title,
      'notes': notes,
      'placeId': placeId,
      'trigger': trigger.name,
      'category': category.name,
      'isCompleted': isCompleted,
      'createdAt': createdAt.toIso8601String(),
      'completedAt': completedAt?.toIso8601String(),
    };
  }

  factory Reminder.fromJson(Map<String, dynamic> json) {
    return Reminder(
      id: json['id'] as String,
      title: json['title'] as String,
      notes: (json['notes'] as String?) ?? '',
      placeId: json['placeId'] as String?,
      trigger: ReminderTrigger.values.byName(
        (json['trigger'] as String?) ?? ReminderTrigger.arrive.name,
      ),
      category: ReminderCategory.values.byName(
        (json['category'] as String?) ?? ReminderCategory.errands.name,
      ),
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}
