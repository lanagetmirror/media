import 'package:flutter/services.dart';

/// Calls into MainActivity.kt for the things Flutter can't do by itself.
class AndroidPlatform {
  AndroidPlatform._();

  static const _channel = MethodChannel('media_mobile/platform');

  /// Called when another app sends a file while we are already running.
  static void onOpenUri(void Function(String uri) handler) {
    _channel.setMethodCallHandler((call) async {
      if (call.method == 'openUri') handler(call.arguments as String);
    });
  }

  /// The file the app was launched with via "Open with", if any.
  static Future<String?> initialUri() => _channel.invokeMethod<String>('initialUri');

  /// Shows the system file picker. Returns a content:// URI or null.
  static Future<String?> pickFile() => _channel.invokeMethod<String>('pickFile');

  static Future<String> filesDir() async =>
      (await _channel.invokeMethod<String>('filesDir'))!;

  static Future<String?> displayName(String uri) =>
      _channel.invokeMethod<String>('displayName', uri);

  static Future<void> keepScreenOn(bool on) =>
      _channel.invokeMethod('keepScreenOn', on);

  /// 0..1 for this window only, or -1 to follow the system setting.
  static Future<void> setBrightness(double value) =>
      _channel.invokeMethod('setBrightness', value);

  static Future<double> getBrightness() async =>
      (await _channel.invokeMethod<double>('getBrightness')) ?? 0.5;
}
