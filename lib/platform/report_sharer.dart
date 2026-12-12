import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:share_plus/share_plus.dart';

/// Where an exported report goes. Abstracted so the export flow can be tested
/// without a share sheet.
abstract class ReportSharer {
  /// Returns true when the sheet was presented.
  Future<bool> shareFile({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String? subject,
    String? text,
  });
}

class PlatformReportSharer implements ReportSharer {
  @override
  Future<bool> shareFile({
    required String fileName,
    required List<int> bytes,
    required String mimeType,
    String? subject,
    String? text,
  }) async {
    final directory = await getTemporaryDirectory();
    final file = File('${directory.path}/$fileName');
    await file.writeAsBytes(bytes, flush: true);

    final result = await SharePlus.instance.share(
      ShareParams(
        files: [XFile(file.path, mimeType: mimeType)],
        subject: subject,
        text: text,
      ),
    );
    return result.status != ShareResultStatus.unavailable;
  }
}
