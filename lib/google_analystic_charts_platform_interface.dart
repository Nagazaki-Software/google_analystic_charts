import 'package:plugin_platform_interface/plugin_platform_interface.dart';

import 'google_analystic_charts_method_channel.dart';

abstract class GoogleAnalysticChartsPlatform extends PlatformInterface {
  /// Constructs a GoogleAnalysticChartsPlatform.
  GoogleAnalysticChartsPlatform() : super(token: _token);

  static final Object _token = Object();

  static GoogleAnalysticChartsPlatform _instance = MethodChannelGoogleAnalysticCharts();

  /// The default instance of [GoogleAnalysticChartsPlatform] to use.
  ///
  /// Defaults to [MethodChannelGoogleAnalysticCharts].
  static GoogleAnalysticChartsPlatform get instance => _instance;

  /// Platform-specific implementations should set this with their own
  /// platform-specific class that extends [GoogleAnalysticChartsPlatform] when
  /// they register themselves.
  static set instance(GoogleAnalysticChartsPlatform instance) {
    PlatformInterface.verifyToken(instance, _token);
    _instance = instance;
  }

  Future<String?> getPlatformVersion() {
    throw UnimplementedError('platformVersion() has not been implemented.');
  }
}
