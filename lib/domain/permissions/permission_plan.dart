/// The four permissions the recorder needs, in the order they must be asked.
enum PermissionKind {
  /// "While using the app". Nothing works without this one.
  foregroundLocation,

  /// Android Activity Recognition / iOS motion. Cheap idle trigger.
  activityRecognition,

  /// "Allow all the time". On Android 11+ this cannot be granted by a dialog;
  /// it has to be done in system settings, which is why it comes after the
  /// foreground grant and why the app explains it first.
  backgroundLocation,

  /// Android 13+ runtime notification permission. Without it the ongoing
  /// recording notice is invisible, and invisible tracking looks broken.
  notifications,
}

/// What the OS currently allows. Kept as plain data so the planner can be unit
/// tested without touching a plugin.
class PermissionSnapshot {
  const PermissionSnapshot({
    this.granted = const <PermissionKind>{},
    this.permanentlyDenied = const <PermissionKind>{},
  });

  final Set<PermissionKind> granted;
  final Set<PermissionKind> permanentlyDenied;

  static const none = PermissionSnapshot();

  bool isGranted(PermissionKind kind) => granted.contains(kind);
  bool isPermanentlyDenied(PermissionKind kind) => permanentlyDenied.contains(kind);

  List<PermissionKind> get missing =>
      PermissionKind.values.where((k) => !isGranted(k)).toList();

  bool get allGranted => missing.isEmpty;

  /// Recording can start with foreground location alone; everything else only
  /// improves accuracy or battery, except notifications which the UI warns about.
  bool get canRecord => isGranted(PermissionKind.foregroundLocation);

  bool get needsSettingsTrip =>
      missing.any((k) => k == PermissionKind.backgroundLocation);

  PermissionSnapshot withGranted(PermissionKind kind) => PermissionSnapshot(
        granted: {...granted, kind},
        // Granting clears any earlier "blocked in settings" mark.
        permanentlyDenied: permanentlyDenied.where((k) => k != kind).toSet(),
      );

  PermissionSnapshot withStatus(PermissionKind kind, {required bool granted, bool permanent = false}) =>
      PermissionSnapshot(
        granted: granted ? {...this.granted, kind} : (this.granted.where((k) => k != kind).toSet()),
        permanentlyDenied: permanent
            ? {...permanentlyDenied, kind}
            : permanentlyDenied.where((k) => k != kind).toSet(),
      );
}

/// Ordering rules, in one place and tested.
class PermissionPlan {
  const PermissionPlan._();

  static const List<PermissionKind> order = <PermissionKind>[
    PermissionKind.foregroundLocation,
    PermissionKind.activityRecognition,
    PermissionKind.backgroundLocation,
    PermissionKind.notifications,
  ];

  /// The next thing to ask for, or null when everything is granted.
  static PermissionKind? next(PermissionSnapshot snapshot) {
    for (final kind in order) {
      if (!snapshot.isGranted(kind)) return kind;
    }
    return null;
  }

  /// Everything still missing, in request order.
  static List<PermissionKind> pending(PermissionSnapshot snapshot) => snapshot.missing
      .toList()
    ..sort((a, b) => order.indexOf(a).compareTo(order.indexOf(b)));

  /// Background location is only ever requested once foreground is granted —
  /// asking early gets a permanent denial on Android 11+.
  static bool canRequest(PermissionSnapshot snapshot, PermissionKind kind) {
    if (kind == PermissionKind.backgroundLocation) {
      return snapshot.isGranted(PermissionKind.foregroundLocation);
    }
    return true;
  }

  /// Short, honest status line for the settings cards.
  static String describe(PermissionSnapshot snapshot, PermissionKind kind) {
    if (snapshot.isGranted(kind)) return 'Allowed';
    if (snapshot.isPermanentlyDenied(kind)) return 'Blocked in system settings';
    return 'Not allowed yet';
  }
}
