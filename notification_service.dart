import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'auth_service.dart';

@pragma('vm:entry-point')
Future<void> keyhanFirebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // هندلر پیام‌های پس‌زمینه FCM (اعلان پیام جدید و تماس ورودی)
}

class NotificationService {
  final FirebaseMessaging _fcm = FirebaseMessaging.instance;
  final FlutterLocalNotificationsPlugin _local = FlutterLocalNotificationsPlugin();
  final AuthService _authService = AuthService();

  static const AndroidNotificationChannel _messageChannel = AndroidNotificationChannel(
    'keyhan_messages',
    'پیام‌های کیهان',
    description: 'اعلان دریافت پیام‌های جدید در کیهان',
    importance: Importance.high,
  );

  static const AndroidNotificationChannel _callChannel = AndroidNotificationChannel(
    'keyhan_calls',
    'تماس‌های کیهان',
    description: 'اعلان تماس صوتی و تصویری ورودی',
    importance: Importance.max,
  );

  Future<void> initialize() async {
    await _fcm.requestPermission(
      alert: true,
      badge: true,
      sound: true,
    );

    const androidInit = AndroidInitializationSettings('@drawable/ic_notification');
    const iosInit = DarwinInitializationSettings();
    await _local.initialize(
      const InitializationSettings(android: androidInit, iOS: iosInit),
    );

    final androidPlugin =
        _local.resolvePlatformSpecificImplementation<AndroidFlutterLocalNotificationsPlugin>();
    await androidPlugin?.createNotificationChannel(_messageChannel);
    await androidPlugin?.createNotificationChannel(_callChannel);

    final token = await _fcm.getToken();
    if (token != null) {
      await _authService.registerCurrentDevice(fcmToken: token);
    }

    _fcm.onTokenRefresh.listen((newToken) {
      _authService.registerCurrentDevice(fcmToken: newToken);
    });

    FirebaseMessaging.onMessage.listen((RemoteMessage msg) {
      final notification = msg.notification;
      if (notification == null) return;
      final isCall = msg.data['type'] == 'incoming_call';
      final channel = isCall ? _callChannel : _messageChannel;

      _local.show(
        notification.hashCode,
        notification.title ?? 'کیهان',
        notification.body ?? '',
        NotificationDetails(
          android: AndroidNotificationDetails(
            channel.id,
            channel.name,
            channelDescription: channel.description,
            importance: channel.importance,
            priority: Priority.high,
          ),
          iOS: const DarwinNotificationDetails(),
        ),
      );
    });
  }
}
