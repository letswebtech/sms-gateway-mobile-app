import '../entities/sms_request.dart';

abstract class SmsGatewayRepository {
  /// Send an SMS using the device's native telephony
  Future<SmsResult> sendSms(SmsRequest request);

  /// Report delivery result back to the microservice
  Future<void> reportDelivery(SmsResult result);

  /// Register this device's FCM token with the microservice
  Future<void> registerDevice(String fcmToken);
}
