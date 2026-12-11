import 'package:firebase_messaging/firebase_messaging.dart';

/// Push setup is called after the caregiver opts into push notifications.
class PushNotificationService {
  PushNotificationService(this.messaging);
  final FirebaseMessaging messaging;

  Future<String?> requestPermissionAndGetToken() async {
    final settings = await messaging.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );
    if (settings.authorizationStatus == AuthorizationStatus.denied) return null;
    return messaging.getToken();
  }

  Stream<RemoteMessage> get foregroundMessages => FirebaseMessaging.onMessage;
  Stream<RemoteMessage> get openedMessages =>
      FirebaseMessaging.onMessageOpenedApp;
}
