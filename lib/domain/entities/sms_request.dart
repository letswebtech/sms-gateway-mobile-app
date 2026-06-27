import 'package:equatable/equatable.dart';

class SmsRequest extends Equatable {
  final String messageId;
  final String phone;
  final String otp;
  final String body;
  final DateTime receivedAt;

  const SmsRequest({
    required this.messageId,
    required this.phone,
    required this.otp,
    required this.body,
    required this.receivedAt,
  });

  @override
  List<Object?> get props => [messageId, phone, otp, body, receivedAt];
}

class SmsResult extends Equatable {
  final String messageId;
  final bool success;
  final String? error;
  final DateTime sentAt;

  const SmsResult({
    required this.messageId,
    required this.success,
    this.error,
    required this.sentAt,
  });

  @override
  List<Object?> get props => [messageId, success, error, sentAt];
}
