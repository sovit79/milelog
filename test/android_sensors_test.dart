import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/platform/android_sensors.dart';
import 'package:flutter/services.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  const activityChannel = EventChannel('milelog/activity');
  const btChannel = EventChannel('milelog/car_bluetooth');

  tearDown(() {
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(activityChannel, null);
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(btChannel, null);
  });

  test('activity source maps native strings to booleans', () async {
    MockStreamHandlerEventSink? sink;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
      activityChannel,
      MockStreamHandler.inline(onListen: (arguments, events) => sink = events),
    );

    final source = AndroidActivitySource(channel: activityChannel);
    final received = <bool>[];
    source.inVehicle.listen(received.add);
    await source.start();

    expect(source.isListening, isTrue);
    sink!.success('in_vehicle');
    sink!.success('not_in_vehicle');
    sink!.success(42); // junk must be ignored, not crash
    await Future<void>.delayed(Duration.zero);

    expect(received, [true, false]);
    await source.stop();
    expect(source.isListening, isFalse);
  });

  test('activity source survives an error event', () async {
    MockStreamHandlerEventSink? sink;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
      activityChannel,
      MockStreamHandler.inline(onListen: (arguments, events) => sink = events),
    );

    final source = AndroidActivitySource(channel: activityChannel);
    final received = <bool>[];
    source.inVehicle.listen(received.add);
    await source.start();

    sink!.error(code: 'denied', message: 'ACTIVITY_RECOGNITION not granted');
    await Future<void>.delayed(Duration.zero);
    expect(source.isListening, isFalse);
    expect(received, isEmpty);
  });

  test('bluetooth source maps connected/disconnected', () async {
    MockStreamHandlerEventSink? sink;
    TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
        .setMockStreamHandler(
      btChannel,
      MockStreamHandler.inline(onListen: (arguments, events) => sink = events),
    );

    final source = AndroidCarBluetoothSource(channel: btChannel);
    final received = <bool>[];
    source.connected.listen(received.add);
    await source.start();

    sink!.success('connected');
    sink!.success('disconnected');
    await Future<void>.delayed(Duration.zero);

    expect(received, [true, false]);
    await source.stop();
  });

  test('a missing native implementation fails quietly', () async {
    // No mock handler registered: the channel has no implementation at all.
    final source = AndroidActivitySource(
      channel: const EventChannel('milelog/activity_missing'),
    );
    final received = <bool>[];
    source.inVehicle.listen(received.add);
    await source.start();
    // A MissingPluginException arrives asynchronously on the stream.
    await Future<void>.delayed(const Duration(milliseconds: 20));

    expect(received, isEmpty);
    // A channel with no native handler simply never emits; starting must not
    // throw and stopping must be safe.
    await source.stop();
  });
}
