import 'package:flutter_local_notifications/flutter_local_notifications.dart';

/// System notifications. The feed sends one every [forceGripAfterScrolls] swipes.
class Notifier {
  Notifier._();

  static final _plugin = FlutterLocalNotificationsPlugin();
  static bool _ready = false;

  /// Asks for permission (iOS when initialising, Android 13+ with its own prompt).
  static Future<void> init() async {
    try {
      await _plugin.initialize(
        settings: const InitializationSettings(
          android: AndroidInitializationSettings('ic_launcher_foreground'),
          iOS: DarwinInitializationSettings(),
        ),
      );
      await _plugin
          .resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>()
          ?.requestNotificationsPermission();
      _ready = true;
    } catch (_) {
      // No notifications then; the warning in the feed still shows.
    }
  }

  static Future<void> show(String title, String body) async {
    if (!_ready) return;
    await _plugin.show(
      id: 0,
      title: title,
      body: body,
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          'greep_feed',
          'Feed',
          channelDescription: 'Meldingen uit de feed',
          importance: Importance.max,
          priority: Priority.high,
        ),
        iOS: DarwinNotificationDetails(),
      ),
    );
  }
}
