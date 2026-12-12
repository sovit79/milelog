/// Every number the tracking state machine obeys, in one place so it can be
/// tuned from Remote Config later without touching the machine itself.
class TrackingConfig {
  const TrackingConfig({
    this.entrySpeedMph = 10,
    this.entrySustain = const Duration(seconds: 30),
    this.exitSpeedMph = 2,
    this.exitSustain = const Duration(minutes: 4),
    this.armTimeout = const Duration(minutes: 3),
    this.minTripMiles = 0.2,
    this.minUsableSamples = 3,
    this.maxAccuracyMeters = 60,
    this.armOnSustainedSpeed = true,
    this.endOnBluetoothDisconnect = true,
  });

  /// ~16 km/h. Below this the phone is walking-around speed and we must not
  /// start a trip.
  final double entrySpeedMph;

  /// Speed has to hold this long before we burn battery on high-accuracy GPS.
  final Duration entrySustain;

  /// Treated as "stopped" (red light, drive-thru).
  final double exitSpeedMph;

  /// How long we stay stopped before the trip is closed. 4 minutes survives
  /// lights, drive-thrus and a quick drop-off without splitting one drive into
  /// three.
  final Duration exitSustain;

  /// A vehicle-activity ping that never turns into real speed is forgotten
  /// after this, so a bus ride next to the car doesn't arm the tracker forever.
  final Duration armTimeout;

  /// Anything shorter is GPS noise (or walking to the mailbox).
  final double minTripMiles;

  /// Guards against one-fix "trips".
  final int minUsableSamples;

  /// Fixes worse than this are dropped from the route and from distance. They
  /// still count for stop detection, which is why a tunnel doesn't end a trip.
  final double maxAccuracyMeters;

  /// Belt-and-braces: arm on sustained speed even if Activity Recognition and
  /// Bluetooth both failed (this is the exact hole MileIQ users complain about).
  final bool armOnSustainedSpeed;

  /// When the car radio disappears the driver is out of the car; closing the
  /// trip immediately is more accurate than waiting 4 minutes.
  final bool endOnBluetoothDisconnect;

  TrackingConfig copyWith({
    double? entrySpeedMph,
    Duration? entrySustain,
    double? exitSpeedMph,
    Duration? exitSustain,
    Duration? armTimeout,
    double? minTripMiles,
    int? minUsableSamples,
    double? maxAccuracyMeters,
    bool? armOnSustainedSpeed,
    bool? endOnBluetoothDisconnect,
  }) =>
      TrackingConfig(
        entrySpeedMph: entrySpeedMph ?? this.entrySpeedMph,
        entrySustain: entrySustain ?? this.entrySustain,
        exitSpeedMph: exitSpeedMph ?? this.exitSpeedMph,
        exitSustain: exitSustain ?? this.exitSustain,
        armTimeout: armTimeout ?? this.armTimeout,
        minTripMiles: minTripMiles ?? this.minTripMiles,
        minUsableSamples: minUsableSamples ?? this.minUsableSamples,
        maxAccuracyMeters: maxAccuracyMeters ?? this.maxAccuracyMeters,
        armOnSustainedSpeed: armOnSustainedSpeed ?? this.armOnSustainedSpeed,
        endOnBluetoothDisconnect:
            endOnBluetoothDisconnect ?? this.endOnBluetoothDisconnect,
      );
}
