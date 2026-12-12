import 'package:flutter/services.dart';

import '../domain/geocoding/geocoder.dart';

/// Android's own geocoder, over the `milelog/geocode` channel. No API key, no
/// per-lookup cost.
class AndroidGeocoder implements Geocoder {
  AndroidGeocoder({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('milelog/geocode');

  final MethodChannel _channel;

  /// A slow lookup must not hold up a report export.
  static const Duration _timeout = Duration(seconds: 4);

  @override
  Future<String?> reverse(double lat, double lng) async {
    try {
      return await _channel
          .invokeMethod<String>('reverse', {'lat': lat, 'lng': lng})
          .timeout(_timeout);
    } on MissingPluginException {
      return null; // tests, iOS before the CLGeocoder wiring
    } on PlatformException {
      return null;
    } catch (_) {
      return null; // TimeoutException
    }
  }
}
