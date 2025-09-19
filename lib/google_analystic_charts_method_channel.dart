import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

import 'google_analystic_charts_platform_interface.dart';

/// An implementation of [GoogleAnalysticChartsPlatform] that uses method channels.
class MethodChannelGoogleAnalysticCharts extends GoogleAnalysticChartsPlatform {
  /// The method channel used to interact with the native platform.
  @visibleForTesting
  final methodChannel = const MethodChannel('google_analystic_charts');

  @override
  Future<String?> getPlatformVersion() async {
    final version = await methodChannel.invokeMethod<String>('getPlatformVersion');
    return version;
  }
}
