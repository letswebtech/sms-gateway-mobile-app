import '../entities/sms_request.dart';
import '../repositories/sms_gateway_repository.dart';

class ProcessSmsRequestUseCase {
  final SmsGatewayRepository _repository;

  const ProcessSmsRequestUseCase(this._repository);

  /// Full pipeline: send SMS → report result to microservice
  Future<SmsResult> execute(SmsRequest request) async {
    final result = await _repository.sendSms(request);
    await _repository.reportDelivery(result);
    return result;
  }
}

class RegisterDeviceUseCase {
  final SmsGatewayRepository _repository;

  const RegisterDeviceUseCase(this._repository);

  Future<void> execute(String fcmToken) async {
    await _repository.registerDevice(fcmToken);
  }
}
