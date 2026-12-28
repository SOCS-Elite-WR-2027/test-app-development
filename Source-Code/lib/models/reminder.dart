import 'package:flutter/material.dart';

import '../utils/constants.dart';

/// Whether a reminder triggers when arriving at or leaving a place.
enum ReminderTrigger {
  arrive,
  leave;

  String get label => this == ReminderTrigger.arrive ? 'Arrive' : 'Leave';
}

/// Priority level for visual emphasis and sorting.
enum ReminderPriority {
  low,
  medium,
  high;

  String get label {
    switch (this) {
      case ReminderPriority.low:
        return 'Low';
      case ReminderPriority.medium:
        return 'Medium';
      case ReminderPriority.high:
        return 'High';
    }
  }
}

/// Logical grouping for filtering and organizing reminders.
enum ReminderCategory {
  shopping,
  college,
  work,
  health,
  personal,
  travel;

  String get label {
    switch (this) {
      case ReminderCategory.shopping:
        return 'Shopping';
      case ReminderCategory.college:
        return 'College';
      case ReminderCategory.work:
        return 'Work';
      case ReminderCategory.health:
        return 'Health';
      case ReminderCategory.personal:
        return 'Personal';
      case ReminderCategory.travel:
        return 'Travel';
    }
  }

  IconData get icon {
    switch (this) {
      case ReminderCategory.shopping:
        return Icons.shopping_bag_rounded;
      case ReminderCategory.college:
        return Icons.school_rounded;
      case ReminderCategory.work:
        return Icons.work_rounded;
      case ReminderCategory.health:
        return Icons.favorite_rounded;
      case ReminderCategory.personal:
        return Icons.person_rounded;
      case ReminderCategory.travel:
        return Icons.flight_takeoff_rounded;
    }
  }

  Color get color {
    switch (this) {
      case ReminderCategory.shopping:
        return const Color(0xFFEC4899);
      case ReminderCategory.college:
        return const Color(0xFF8B5CF6);
      case ReminderCategory.work:
        return const Color(0xFF2563EB);
      case ReminderCategory.health:
        return const Color(0xFF16A34A);
      case ReminderCategory.personal:
        return const Color(0xFF0EA5E9);
      case ReminderCategory.travel:
        return const Color(0xFFF59E0B);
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
    this.radiusMeters = AppConstants.defaultRadiusMeters,
    this.trigger = ReminderTrigger.arrive,
    this.category = ReminderCategory.shopping,
    this.priority = ReminderPriority.medium,
    this.scheduledAt,
    this.isCompleted = false,
    required this.createdAt,
    this.completedAt,
  });

  final String id;
  final String title;
  final String notes;
  final String? placeId;
  final double radiusMeters;
  final ReminderTrigger trigger;
  final ReminderCategory category;
  final ReminderPriority priority;
  final DateTime? scheduledAt;
  final bool isCompleted;
  final DateTime createdAt;
  final DateTime? completedAt;

  Reminder copyWith({
    String? id,
    String? title,
    String? notes,
    String? placeId,
    double? radiusMeters,
    ReminderTrigger? trigger,
    ReminderCategory? category,
    ReminderPriority? priority,
    DateTime? scheduledAt,
    bool clearScheduledAt = false,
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
      radiusMeters: radiusMeters ?? this.radiusMeters,
      trigger: trigger ?? this.trigger,
      category: category ?? this.category,
      priority: priority ?? this.priority,
      scheduledAt: clearScheduledAt ? null : (scheduledAt ?? this.scheduledAt),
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
      'radiusMeters': radiusMeters,
      'trigger': trigger.name,
      'category': category.name,
      'priority': priority.name,
      'scheduledAt': scheduledAt?.toIso8601String(),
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
      radiusMeters: (json['radiusMeters'] as num?)?.toDouble() ??
          AppConstants.defaultRadiusMeters,
      trigger: ReminderTrigger.values.byName(
        (json['trigger'] as String?) ?? ReminderTrigger.arrive.name,
      ),
      category: ReminderCategory.values.firstWhere(
        (c) => c.name == (json['category'] as String?),
        orElse: () => ReminderCategory.shopping,
      ),
      priority: ReminderPriority.values.byName(
        (json['priority'] as String?) ?? ReminderPriority.medium.name,
      ),
      scheduledAt: json['scheduledAt'] != null
          ? DateTime.parse(json['scheduledAt'] as String)
          : null,
      isCompleted: (json['isCompleted'] as bool?) ?? false,
      createdAt: DateTime.parse(json['createdAt'] as String),
      completedAt: json['completedAt'] != null
          ? DateTime.parse(json['completedAt'] as String)
          : null,
    );
  }
}
