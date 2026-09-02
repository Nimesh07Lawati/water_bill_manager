import 'dart:io';

import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';

/// Where a generated PDF ended up on disk, plus a label short enough to put
/// in a snackbar so the user knows where to go looking for it.
class SavedPdf {
  const SavedPdf({required this.file, required this.locationLabel});

  final File file;

  /// Human-facing folder name — 'Downloads' on Android, 'Files app' on iOS,
  /// or 'app storage' when we had to fall back to the sandbox.
  final String locationLabel;

  String get fileName => file.uri.pathSegments.last;
}

/// Thrown when the bytes could not be written anywhere the user can reach.
/// The caller is expected to offer the share sheet instead.
class PdfSaveException implements Exception {
  const PdfSaveException(this.message);
  final String message;

  @override
  String toString() => 'PdfSaveException: $message';
}

/// Writes report PDFs to a real folder on the device instead of handing them
/// to the share sheet.
///
/// Android gets the public `Download/` folder, which is what a user means by
/// "downloaded" — it shows up in the Files/Downloads app and survives an
/// uninstall. iOS has no such folder, so the app's Documents directory is
/// used; `UIFileSharingEnabled` in Info.plist is what makes that directory
/// visible under Files › On My iPhone › Elite Khaneypani.
class PdfDownloadService {
  const PdfDownloadService();

  Future<SavedPdf> save(List<int> bytes, String fileName) async {
    final (directory, label) = await _targetDirectory();

    try {
      return await _write(bytes, fileName, directory, label);
    } on FileSystemException {
      // Public Download/ can be refused: pre-API-29 the legacy storage grant
      // is still required, and some OEM builds lock the folder down. Ask for
      // the grant once, then retry; the request is a no-op on the versions
      // that do not use it.
      if (Platform.isAndroid && (await Permission.storage.request()).isGranted) {
        try {
          return await _write(bytes, fileName, directory, label);
        } on FileSystemException {
          // Fall through to the sandbox below.
        }
      }

      final fallback = await getApplicationDocumentsDirectory();
      if (fallback.path == directory.path) {
        throw const PdfSaveException('Could not write the file to storage.');
      }
      try {
        return await _write(bytes, fileName, fallback, 'app storage');
      } on FileSystemException {
        throw const PdfSaveException('Could not write the file to storage.');
      }
    }
  }

  Future<SavedPdf> _write(
    List<int> bytes,
    String fileName,
    Directory directory,
    String label,
  ) async {
    if (!directory.existsSync()) directory.createSync(recursive: true);
    final file = File(_uniquePath(directory, fileName));
    await file.writeAsBytes(bytes, flush: true);
    return SavedPdf(file: file, locationLabel: label);
  }

  /// The folder to write into, with the label to show for it.
  Future<(Directory, String)> _targetDirectory() async {
    if (Platform.isAndroid) {
      final downloads = await _androidDownloadsDirectory();
      if (downloads != null) return (downloads, 'Downloads');
      return (await getApplicationDocumentsDirectory(), 'app storage');
    }
    return (await getApplicationDocumentsDirectory(), 'the Files app');
  }

  /// Resolves `/storage/emulated/0/Download`.
  ///
  /// path_provider only ever hands back app-scoped paths
  /// (`…/Android/data/<pkg>/files`), so the shared-storage root is recovered
  /// by cutting that path at `/Android/`. From API 30 an app may create its
  /// own files in `Download/` without any permission; below that the legacy
  /// WRITE_EXTERNAL_STORAGE grant is needed, which [save] asks for only if
  /// the write actually fails.
  Future<Directory?> _androidDownloadsDirectory() async {
    final external = await getExternalStorageDirectory();
    if (external == null) return null;

    final marker = external.path.indexOf('/Android/');
    if (marker == -1) return null;

    return Directory('${external.path.substring(0, marker)}/Download');
  }

  /// Saving the same report twice should not silently replace the first copy,
  /// so `due-report.pdf` becomes `due-report (1).pdf`.
  String _uniquePath(Directory directory, String fileName) {
    final dot = fileName.lastIndexOf('.');
    final stem = dot == -1 ? fileName : fileName.substring(0, dot);
    final extension = dot == -1 ? '' : fileName.substring(dot);

    var candidate = '${directory.path}/$fileName';
    var counter = 1;
    while (File(candidate).existsSync()) {
      candidate = '${directory.path}/$stem ($counter)$extension';
      counter++;
    }
    return candidate;
  }
}
