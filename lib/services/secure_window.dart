import 'package:flutter/services.dart';

/// Blocks screenshots and the recents preview while a recovery phrase is on screen.
class SecureWindow {
  static const _ch = MethodChannel('alpha_go/secure_window');
  static Future<void> on() => _ch.invokeMethod('set', true).catchError((_) {});
  static Future<void> off() => _ch.invokeMethod('set', false).catchError((_) {});
}
