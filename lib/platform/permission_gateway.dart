import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/permissions/permission_plan.dart';

/// The only place that talks to the OS permission APIs.
///
/// Location comes from geolocator; motion and notification permission come from
/// a small platform channel implemented in `MainActivity.kt`, because the
/// permission_handler Android package does not compile against this project's
/// Gradle/Kotlin toolchain.
abstract class PermissionGateway {
  Future<PermissionSnapshot> snapshot();

  /// Asks for one permission. Returns true when it became granted.
  Future<bool> request(PermissionKind kind);

  /// For the cases no dialog can fix (background location, permanently denied).
  Future<void> openSystemSettings();
}

class PlatformPermissionGateway implements PermissionGateway {
  PlatformPermissionGateway({MethodChannel? channel})
      : _channel = channel ?? const MethodChannel('milelog/permissions');

  final MethodChannel _channel;

  @override
  Future<PermissionSnapshot> snapshot() async {
    final granted = <PermissionKind>{};
    final denied = <PermissionKind>{};

    final location = await Geolocator.checkPermission();
    if (location == LocationPermission.always) {
      granted
        ..add(PermissionKind.foregroundLocation)
        ..add(PermissionKind.backgroundLocation);
    } else if (location == LocationPermission.whileInUse) {
      granted.add(PermissionKind.foregroundLocation);
    } else if (location == LocationPermission.deniedForever) {
      denied
        ..add(PermissionKind.foregroundLocation)
        ..add(PermissionKind.backgroundLocation);
    }

    try {
      final status = await _channel.invokeMapMethod<String, bool>('status');
      if (status?['activityRecognition'] == true) {
        granted.add(PermissionKind.activityRecognition);
      }
      if (status?['notifications'] == true) {
        granted.add(PermissionKind.notifications);
      }
    } on MissingPluginException {
      // Non-Android host (or a widget test): assume nothing is granted.
    } on PlatformException {
      // Same.
    }

    return PermissionSnapshot(granted: granted, permanentlyDenied: denied);
  }

  @override
  Future<bool> request(PermissionKind kind) async {
    switch (kind) {
      case PermissionKind.foregroundLocation:
        final result = await Geolocator.requestPermission();
        return result == LocationPermission.whileInUse ||
            result == LocationPermission.always;

      case PermissionKind.backgroundLocation:
        // Android 11+ refuses to show "Allow all the time" in a dialog; the
        // only honest path is the system settings page.
        await Geolocator.openAppSettings();
        return (await Geolocator.checkPermission()) == LocationPermission.always;

      case PermissionKind.activityRecognition:
      case PermissionKind.notifications:
        try {
          return await _channel.invokeMethod<bool>(
                'request',
                {'kind': kind.name},
              ) ??
              false;
        } on MissingPluginException {
          return false;
        } on PlatformException {
          return false;
        }
    }
  }

  @override
  Future<void> openSystemSettings() => Geolocator.openAppSettings();
}
