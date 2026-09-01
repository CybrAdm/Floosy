import 'package:flutter/foundation.dart';
import 'package:flosy/local_storage.dart';
import 'package:local_auth/local_auth.dart';

class BiometricService {
  final LocalAuthentication _auth = LocalAuthentication();

  Future<bool> hasLocalLogin() => LocalStorageService.isLoggedIn();

  Future<bool> canUseBiometrics() async {
    if (kIsWeb) return false;
    try {
      final supported = await _auth.isDeviceSupported();
      final canCheck = await _auth.canCheckBiometrics;
      if (!supported || !canCheck) return false;
      final available = await _auth.getAvailableBiometrics();
      return available.isNotEmpty;
    } catch (_) {
      return false;
    }
  }

  Future<bool> authenticate({required String reason}) async {
    if (!await canUseBiometrics()) return false;
    try {
      return await _auth.authenticate(localizedReason: reason);
    } catch (e) {
      if (kDebugMode) {
        debugPrint('Biometric error: $e');
      }
      return false;
    }
  }

  Future<void> clearCredentials() async {}

  Future<void> saveCredentials({
    required String email,
    required String password,
  }) async {}
}
