import 'package:flutter/material.dart';
import 'package:local_auth/local_auth.dart';

class AuthProvider with ChangeNotifier {
  final LocalAuthentication auth = LocalAuthentication();
  bool _isAuthenticated = false;
  bool _isBiometricEnabled = false;

  bool get isAuthenticated => _isAuthenticated;
  bool get isBiometricEnabled => _isBiometricEnabled;

  Future<bool> authenticate() async {
    if (!_isBiometricEnabled) {
      _isAuthenticated = true;
      notifyListeners();
      return true;
    }
    try {
      final bool canAuthenticateWithBiometrics = await auth.canCheckBiometrics;
      final bool canAuthenticate = canAuthenticateWithBiometrics || await auth.isDeviceSupported();

      if (!canAuthenticate) {
        _isAuthenticated = true;
        notifyListeners();
        return true;
      }

      _isAuthenticated = await auth.authenticate(
        localizedReason: 'Gunakan Sidik Jari/Wajah untuk membuka Diary Anda',
        options: const AuthenticationOptions(
          biometricOnly: false,
          stickyAuth: true,
        ),
      );
      notifyListeners();
      return _isAuthenticated;
    } catch (e) {
      return false;
    }
  }

  void setBiometricEnabled(bool value) {
    _isBiometricEnabled = value;
    notifyListeners();
  }

  void lock() {
    _isAuthenticated = false;
    notifyListeners();
  }
}
