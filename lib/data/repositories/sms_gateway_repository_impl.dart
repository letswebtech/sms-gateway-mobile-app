import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:telephony/telephony.dart';

import '../../domain/entities/sms_request.dart';
import '../../domain/repositories/sms_gateway_repository.dart';
import '../datasources/gateway_config.dart';

class SmsGatewayRepositoryImpl implements SmsGatewayRepository {
  final Telephony _telephony = Telephony.instance;

  @override
  Future<SmsResult> sendSms(SmsRequest request) async {
    try {
      // Request SMS permission if not already granted
      final permGranted = await _telephony.requestPhoneAndSmsPermissions;
      if (permGranted != true) {
        return SmsResult(
          messageId: request.messageId,
          success: false,
          error: 'SMS permission denied',
          sentAt: DateTime.now(),
        );
      }

      await _telephony.sendSms(
        to: request.phone,
        message: request.body,
      );

      return SmsResult(
        messageId: request.messageId,
        success: true,
        error: null,
        sentAt: DateTime.now(),
      );
    } catch (e) {
      return SmsResult(
        messageId: request.messageId,
        success: false,
        error: e.toString(),
        sentAt: DateTime.now(),
      );
    }
  }

  @override
  Future<void> reportDelivery(SmsResult result) async {
    final config = await GatewayConfig.load();
    if (config == null) return;

    try {
      await http.post(
        Uri.parse('${config.gatewayUrl}/api/callback/delivery'),
        headers: {
          'Content-Type': 'application/json',
          'Authorization': 'Bearer ${config.apiKey}',
        },
        body: jsonEncode({
          'messageId': result.messageId,
          'success': result.success,
          if (result.error != null) 'error': result.error,
        }),
      );
    } catch (_) {
      // Best-effort – microservice has a timeout anyway
    }
  }

  @override
  Future<void> registerDevice(String fcmToken) async {
    final config = await GatewayConfig.load();
    if (config == null) return;

    await http.post(
      Uri.parse('${config.gatewayUrl}/api/gateway/register'),
      headers: {
        'Content-Type': 'application/json',
        'Authorization': 'Bearer ${config.apiKey}',
      },
      body: jsonEncode({'fcmToken': fcmToken}),
    );
  }
}
