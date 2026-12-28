import 'dart:async';

import '../models/reminder.dart';

/// Permission state for posting local reminder notifications.
enum NotificationPermissionStatus {
  unknown,
  granted,
  denied,
}

/// Payload emitted when a local notification is displayed or tapped.
class LocalNotificationPayload {
  const LocalNotificationPayload({
    required this.reminderId,
    required this.title,
    required this.body,
    required this.shownAt,
  });

  final String reminderId;
  final String title;
  final String body;
  final DateTime shownAt;
}

/// Abstraction for dispatching local reminder alerts, managing permissions,
/// and handling notification taps.
abstract class NotificationService {
  Stream<String> get onNotificationTap;
  Stream<LocalNotificationPayload> get onNotificationShown;

  Future<void> initialize();
  Future<NotificationPermissionStatus> checkPermission();
  Future<NotificationPermissionStatus> requestPermission();
  Future<void> showReminderAlert(Reminder reminder, {String? placeName});
  void simulateTap(String reminderId);
  void dispose();
}

/// Safe local notification implementation that works across Android, Web, and
/// widget tests, emitting tap and display events for in-app handling.
class LogNotificationService implements NotificationService {
  final _tapController = StreamController<String>.broadcast();
  final _shownController = StreamController<LocalNotificationPayload>.broadcast();
  final List<LocalNotificationPayload> _history = [];
  NotificationPermissionStatus _permissionStatus =
      NotificationPermissionStatus.unknown;

  List<LocalNotificationPayload> get history => List.unmodifiable(_history);

  @override
  Stream<String> get onNotificationTap => _tapController.stream;

  @override
  Stream<LocalNotificationPayload> get onNotificationShown =>
      _shownController.stream;

  @override
  Future<void> initialize() async {}

  @override
  Future<NotificationPermissionStatus> checkPermission() async =>
      _permissionStatus;

  @override
  Future<NotificationPermissionStatus> requestPermission() async {
    _permissionStatus = NotificationPermissionStatus.granted;
    return _permissionStatus;
  }

  @override
  Future<void> showReminderAlert(Reminder reminder, {String? placeName}) async {
    if (_permissionStatus == NotificationPermissionStatus.unknown) {
      await requestPermission();
    }
    if (_permissionStatus == NotificationPermissionStatus.denied) {
      return;
    }

    final actionText = reminder.trigger == ReminderTrigger.arrive
        ? 'Arrived at'
        : 'Left';
    final locationText = placeName ?? reminder.category.label;
    final payload = LocalNotificationPayload(
      reminderId: reminder.id,
      title: reminder.title,
      body: '$actionText $locationText',
      shownAt: DateTime.now(),
    );
    _history.add(payload);
    _shownController.add(payload);
  }

  @override
  void simulateTap(String reminderId) {
    if (!_tapController.isClosed) {
      _tapController.add(reminderId);
    }
  }

  @override
  void dispose() {
    _tapController.close();
    _shownController.close();
  }
}
