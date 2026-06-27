import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import 'core/network/fcm_handler.dart';
import 'data/repositories/sms_gateway_repository_impl.dart';
import 'domain/usecases/sms_usecases.dart';
import 'presentation/bloc/gateway_bloc.dart';
import 'presentation/pages/home_page.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Firebase must be initialized before the background handler is registered
  await Firebase.initializeApp();

  // Register the top-level background message handler
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  // Initialize foreground FCM handling + local notifications
  await FcmHandler.initialize();

  runApp(const SmsGatewayApp());
}

class SmsGatewayApp extends StatelessWidget {
  const SmsGatewayApp({super.key});

  @override
  Widget build(BuildContext context) {
    final repository = SmsGatewayRepositoryImpl();
    final registerDevice = RegisterDeviceUseCase(repository);

    return BlocProvider(
      create: (_) => GatewayBloc(registerDevice: registerDevice)
        ..add(GatewayInitialized()),
      child: MaterialApp(
        title: 'SMS Gateway',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          brightness: Brightness.dark,
          colorScheme: ColorScheme.dark(
            primary: const Color(0xFF1DB954),
            surface: const Color(0xFF1A1A1A),
          ),
          scaffoldBackgroundColor: const Color(0xFF0F0F0F),
        ),
        home: const HomePage(),
      ),
    );
  }
}
