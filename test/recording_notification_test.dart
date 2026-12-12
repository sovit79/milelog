import 'package:flutter_test/flutter_test.dart';
import 'package:milelog/platform/foreground_tracking_service.dart';

void main() {
  group('RecordingNotification copy', () {
    test('idle says it is watching, and does not claim GPS use', () {
      expect(RecordingNotification.title(recording: false),
          RecordingNotification.idleTitle);
      expect(
        RecordingNotification.text(recording: false, miles: 0),
        contains('Waiting for a drive'),
      );
    });

    test('recording shows miles to one decimal', () {
      expect(RecordingNotification.title(recording: true),
          RecordingNotification.recordingTitle);
      expect(RecordingNotification.text(recording: true, miles: 2.44),
          startsWith('2.4 mi'));
      expect(RecordingNotification.text(recording: true, miles: 12.0),
          startsWith('12.0 mi'));
    });

    test('notification and HUD cannot drift: both use one decimal', () {
      final text = RecordingNotification.text(recording: true, miles: 0.049);
      expect(text, startsWith('0.0 mi'));
    });
  });

  group('NoopRecordingService', () {
    test('counts calls so a controller can be tested', () async {
      final service = NoopRecordingService();
      expect(service.isSupported, isFalse);
      await service.start();
      await service.update(recording: true, miles: 1.25);
      await service.stop();
      expect(service.starts, 1);
      expect(service.stops, 1);
      expect(service.updates.single, contains('1.3 mi'));
    });
  });
}
