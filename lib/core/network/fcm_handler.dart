import 'dart:convert';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter_local_notifications/flutter_local_notifications.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:telephony/telephony.dart';
import 'package:http/http.dart' as http;

import '../../core/constants/app_constants.dart';
import '../../data/datasources/gateway_config.dart';

// ─────────────────────────────────────────────────────────────────────────────
// TOP-LEVEL background handler  (runs in an isolate – no BuildContext available)
// ─────────────────────────────────────────────────────────────────────────────

@pragma('vm:entry-point')
Future<void> firebaseMessagingBackgroundHandler(RemoteMessage message) async {
  // Firebase needs to be initialized in the isolate
  // await Firebase.initializeApp(); ← already called in main via ensureInitialized

  if (message.data['type'] == AppConstants.kFcmTypeSendSms) {
    await _processSmsRequest(message.data);
  }
}

/// Shared processing logic used by foreground, background, and terminated handlers
Future<void> _processSmsRequest(Map<String, dynamic> data) async {
  final messageId = data['messageId'] as String?;
  final phone = data['phone'] as String?;
  final body = data['body'] as String?;

  if (messageId == null || phone == null || body == null) return;

  final telephony = Telephony.instance;
  bool sent = false;
  String? errorMsg;

  try {
    await telephony.sendSms(
      to: phone,
      message: body,
    );
    sent = true;
  } catch (e) {
    errorMsg = e.toString();
  }

  // Update stats in SharedPreferences
  final prefs = await SharedPreferences.getInstance();
  if (sent) {
    final total = (prefs.getInt(AppConstants.kTotalSent) ?? 0) + 1;
    await prefs.setInt(AppConstants.kTotalSent, total);
  } else {
    final total = (prefs.getInt(AppConstants.kTotalFailed) ?? 0) + 1;
    await prefs.setInt(AppConstants.kTotalFailed, total);
  }

  // Report back to microservice
  final config = await GatewayConfig.load();
  if (config != null) {
    try {
      await http.post(
        Uri.parse('${config.gatewayUrl}/api/callback/delivery'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${config.apiKey}',
        },
        body: jsonEncode({
          'messageId': messageId,
          'success': sent,
          if (errorMsg != null) 'error': errorMsg,
        }),
      );
    } catch (_) {}
  }
}

// ─────────────────────────────────────────────────────────────────────────────
// FcmHandler – manages foreground messages and local notifications
// ─────────────────────────────────────────────────────────────────────────────

class FcmHandler {
  static final FlutterLocalNotificationsPlugin _localNotifications =
      FlutterLocalNotificationsPlugin();

  static Future<void> initialize() async {
    // Local notifications setup
    const androidInit = AndroidInitializationSettings('@mipmap/ic_launcher');
    await _localNotifications.initialize(
      settings: const InitializationSettings(android: androidInit),
    );

    // Create high-importance notification channel
    const channel = AndroidNotificationChannel(
      AppConstants.kNotificationChannelId,
      AppConstants.kNotificationChannelName,
      importance: Importance.low,
      enableLights: false,
      playSound: false,
    );
    await _localNotifications
        .resolvePlatformSpecificImplementation<
            AndroidFlutterLocalNotificationsPlugin>()
        ?.createNotificationChannel(channel);

    // Request permission
    final messaging = FirebaseMessaging.instance;
    await messaging.requestPermission(alert: false, badge: false, sound: false);

    // Foreground messages
    FirebaseMessaging.onMessage.listen((RemoteMessage message) async {
      if (message.data['type'] == AppConstants.kFcmTypeSendSms) {
        await _processSmsRequest(message.data);
        _showStatusNotification(message.data['phone'] ?? '');
      }
    });

    // Handle token refresh
    messaging.onTokenRefresh.listen(_onTokenRefresh);
  }

  static Future<void> _onTokenRefresh(String token) async {
    final config = await GatewayConfig.load();
    if (config == null) return;

    try {
      await http.post(
        Uri.parse('${config.gatewayUrl}/api/gateway/register'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${config.apiKey}',
        },
        body: jsonEncode({'fcmToken': token}),
      );
    } catch (_) {}
  }

  static void _showStatusNotification(String phone) {
    final masked = phone.length > 4 ? '***${phone.substring(phone.length - 4)}' : phone;
    _localNotifications.show(
      id: DateTime.now().millisecond,
      title : 'SMS sent',
      body: 'OTP relayed to $masked',
      notificationDetails: const NotificationDetails(
        android: AndroidNotificationDetails(
          AppConstants.kNotificationChannelId,
          AppConstants.kNotificationChannelName,
          importance: Importance.low,
          priority: Priority.low,
          silent: true,
        ),
      ),
    );
  }
}
