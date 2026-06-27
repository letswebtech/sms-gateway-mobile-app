import 'package:shared_preferences/shared_preferences.dart';
import '../../core/constants/app_constants.dart';

class GatewayConfig {
  final String gatewayUrl;
  final String apiKey;

  const GatewayConfig({required this.gatewayUrl, required this.apiKey});

  static Future<GatewayConfig?> load() async {
    final prefs = await SharedPreferences.getInstance();
    final url = prefs.getString(AppConstants.kGatewayUrl);
    final key = prefs.getString(AppConstants.kApiKey);
    if (url == null || key == null) return null;
    return GatewayConfig(gatewayUrl: url, apiKey: key);
  }

  Future<void> save() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString(AppConstants.kGatewayUrl, gatewayUrl);
    await prefs.setString(AppConstants.kApiKey, apiKey);
    await prefs.setBool(AppConstants.kIsConfigured, true);
  }
}
