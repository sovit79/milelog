import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../app/providers.dart';
import '../../domain/permissions/permission_plan.dart';

/// Live permission state. Starts as "nothing known" and is filled by [refresh];
/// nothing here touches a plugin until a screen asks, so the app can boot (and
/// widget tests can run) without any OS permission calls.
final permissionSnapshotProvider =
    NotifierProvider<PermissionController, PermissionSnapshot>(PermissionController.new);

class PermissionController extends Notifier<PermissionSnapshot> {
  @override
  PermissionSnapshot build() => PermissionSnapshot.none;

  Future<void> refresh() async {
    try {
      state = await ref.read(permissionGatewayProvider).snapshot();
    } catch (_) {
      // A plugin failure must not take the UI down; the cards just stay "not
      // allowed yet" and every action becomes a no-op.
    }
  }

  Future<bool> request(PermissionKind kind) async {
    if (!PermissionPlan.canRequest(state, kind)) return false;
    var granted = false;
    try {
      granted = await ref.read(permissionGatewayProvider).request(kind);
    } catch (_) {
      granted = false;
    }
    await refresh();
    return granted;
  }

  /// Walks the checklist in order. Background location opens system settings,
  /// so the caller should refresh again when the app resumes.
  Future<void> requestAllMissing() async {
    for (final kind in PermissionPlan.pending(state)) {
      if (state.isGranted(kind)) continue;
      if (!PermissionPlan.canRequest(state, kind)) continue;
      final ok = await request(kind);
      // Stop at the first hard stop: if foreground location is refused there is
      // no point walking the rest.
      if (!ok && kind == PermissionKind.foregroundLocation) return;
    }
  }

  Future<void> openSettings() async {
    try {
      await ref.read(permissionGatewayProvider).openSystemSettings();
    } catch (_) {}
  }
}
