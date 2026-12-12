/// How a trip got classified. Stored as TEXT so the column stays readable in a
/// SQLite browser and survives enum reordering.
enum TripCategory {
  unclassified,
  business,
  personal;

  bool get isBusiness => this == TripCategory.business;
  bool get isPersonal => this == TripCategory.personal;
}

/// What woke the tracker up. Kept in the trip row so we can measure later
/// whether Bluetooth arming or Activity Recognition is actually better.
enum DetectionSource {
  /// Android Activity Recognition / iOS CMMotionActivity reported automotive.
  activity,

  /// Car head-unit Bluetooth (dis)connected.
  bluetooth,

  /// Sustained speed fallback when both signals above were missed.
  speed,

  /// User typed the trip in.
  manual,
}
