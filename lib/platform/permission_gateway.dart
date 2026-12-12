import 'dart:io' show Platform;

import 'package:geolocator/geolocator.dart';
import 'package:permission_handler/permission_handler.dart' as ph;

import '../domain/permissions/permission_plan.dart';

/// The only place that talks to the OS permission APIs. Everything else works
/// against this interface, so the whole flow can be tested with a fake.
abstract class PermissionGateway {
  Future<PermissionSnapshot> snapshot();

  /// Asks for one permission. Returns true when it became granted.
  Future<bool> request(PermissionKind kind);

  /// For the cases no dialog can fix (background location, permanently denied).
  Future<void> openSystemSettings();
}

class PlatformPermissionGateway implements PermissionGateway {
  bool get _isAndroid => Platform.isAndroid;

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

    // Activity recognition is Android-only; iOS uses motion, which has no
    // runtime dialog and no permission_handler status.
    if (_isAndroid) {
      final activity = await ph.Permission.activityRecognition.status;
      if (activity.isGranted || activity.isLimited) {
        granted.add(PermissionKind.activityRecognition);
      } else if (activity.isPermanentlyDenied) {
        denied.add(PermissionKind.activityRecognition);
      }
    } else {
      granted.add(PermissionKind.activityRecognition);
    }

    final notifications = await ph.Permission.notification.status;
    if (notifications.isGranted || notifications.isLimited) {
      granted.add(PermissionKind.notifications);
    } else if (notifications.isPermanentlyDenied) {
      denied.add(PermissionKind.notifications);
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
        if (_isAndroid) {
          await Geolocator.openAppSettings();
          return (await Geolocator.checkPermission()) == LocationPermission.always;
        }
        final result = await Geolocator.requestPermission();
        return result == LocationPermission.always;

      case PermissionKind.activityRecognition:
        if (!_isAndroid) return true;
        final status = await ph.Permission.activityRecognition.request();
        return status.isGranted || status.isLimited;

      case PermissionKind.notifications:
        final status = await ph.Permission.notification.request();
        return status.isGranted || status.isLimited;
    }
  }

  @override
  Future<void> openSystemSettings() => Geolocator.openAppSettings();
}
