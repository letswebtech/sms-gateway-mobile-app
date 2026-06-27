import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:shared_preferences/shared_preferences.dart';

import '../../core/constants/app_constants.dart';
import '../../data/datasources/gateway_config.dart';
import '../../domain/usecases/sms_usecases.dart';

// ── Events ────────────────────────────────────────────────────────────────────

abstract class GatewayEvent extends Equatable {
  const GatewayEvent();
  @override
  List<Object?> get props => [];
}

class GatewayInitialized extends GatewayEvent {}

class GatewayConfigSaved extends GatewayEvent {
  final String gatewayUrl;
  final String apiKey;
  const GatewayConfigSaved({required this.gatewayUrl, required this.apiKey});
  @override
  List<Object?> get props => [gatewayUrl, apiKey];
}

class GatewayStatsRefreshed extends GatewayEvent {}

// ── States ────────────────────────────────────────────────────────────────────

class GatewayState extends Equatable {
  final bool isConfigured;
  final bool isRegistering;
  final String? fcmToken;
  final String? gatewayUrl;
  final int totalSent;
  final int totalFailed;
  final String? error;

  const GatewayState({
    this.isConfigured = false,
    this.isRegistering = false,
    this.fcmToken,
    this.gatewayUrl,
    this.totalSent = 0,
    this.totalFailed = 0,
    this.error,
  });

  GatewayState copyWith({
    bool? isConfigured,
    bool? isRegistering,
    String? fcmToken,
    String? gatewayUrl,
    int? totalSent,
    int? totalFailed,
    String? error,
  }) {
    return GatewayState(
      isConfigured: isConfigured ?? this.isConfigured,
      isRegistering: isRegistering ?? this.isRegistering,
      fcmToken: fcmToken ?? this.fcmToken,
      gatewayUrl: gatewayUrl ?? this.gatewayUrl,
      totalSent: totalSent ?? this.totalSent,
      totalFailed: totalFailed ?? this.totalFailed,
      error: error,
    );
  }

  @override
  List<Object?> get props => [
        isConfigured,
        isRegistering,
        fcmToken,
        gatewayUrl,
        totalSent,
        totalFailed,
        error,
      ];
}

// ── BLoC ──────────────────────────────────────────────────────────────────────

class GatewayBloc extends Bloc<GatewayEvent, GatewayState> {
  final RegisterDeviceUseCase _registerDevice;

  GatewayBloc({required RegisterDeviceUseCase registerDevice})
      : _registerDevice = registerDevice,
        super(const GatewayState()) {
    on<GatewayInitialized>(_onInitialized);
    on<GatewayConfigSaved>(_onConfigSaved);
    on<GatewayStatsRefreshed>(_onStatsRefreshed);
  }

  Future<void> _onInitialized(
    GatewayInitialized event,
    Emitter<GatewayState> emit,
  ) async {
    final config = await GatewayConfig.load();
    final prefs = await SharedPreferences.getInstance();
    final token = await FirebaseMessaging.instance.getToken();

    emit(state.copyWith(
      isConfigured: config != null,
      fcmToken: token,
      gatewayUrl: config?.gatewayUrl,
      totalSent: prefs.getInt(AppConstants.kTotalSent) ?? 0,
      totalFailed: prefs.getInt(AppConstants.kTotalFailed) ?? 0,
    ));
  }

  Future<void> _onConfigSaved(
    GatewayConfigSaved event,
    Emitter<GatewayState> emit,
  ) async {
    emit(state.copyWith(isRegistering: true, error: null));

    try {
      final config = GatewayConfig(
        gatewayUrl: event.gatewayUrl.trimRight().replaceAll(RegExp(r'/$'), ''),
        apiKey: event.apiKey.trim(),
      );
      await config.save();

      final token = await FirebaseMessaging.instance.getToken();
      if (token != null) {
        await _registerDevice.execute(token);
      }

      emit(state.copyWith(
        isConfigured: true,
        isRegistering: false,
        gatewayUrl: config.gatewayUrl,
        fcmToken: token,
      ));
    } catch (e) {
      emit(state.copyWith(
        isRegistering: false,
        error: 'Failed to register: ${e.toString()}',
      ));
    }
  }

  Future<void> _onStatsRefreshed(
    GatewayStatsRefreshed event,
    Emitter<GatewayState> emit,
  ) async {
    final prefs = await SharedPreferences.getInstance();
    emit(state.copyWith(
      totalSent: prefs.getInt(AppConstants.kTotalSent) ?? 0,
      totalFailed: prefs.getInt(AppConstants.kTotalFailed) ?? 0,
    ));
  }
}
