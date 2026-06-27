class AppConstants {
  AppConstants._();

  // SharedPreferences keys
  static const String kGatewayUrl = 'gateway_url';
  static const String kApiKey = 'api_key';
  static const String kIsConfigured = 'is_configured';
  static const String kTotalSent = 'total_sent';
  static const String kTotalFailed = 'total_failed';

  // FCM message type
  static const String kFcmTypeSendSms = 'SEND_SMS';

  // Notification channel
  static const String kNotificationChannelId = 'sms_gateway_channel';
  static const String kNotificationChannelName = 'SMS Gateway';
}
