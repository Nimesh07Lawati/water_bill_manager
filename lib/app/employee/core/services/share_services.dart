import 'dart:ui' as ui;
import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';

//rebase test
class ShareService {
  static Future<void> shareText(String text) async {
    await SharePlus.instance.share(ShareParams(text: text));
  }

  static Future<void> shareQrImage({
    required GlobalKey qrCardKey,
    required String caption,
  }) async {
    final bytes = await _captureQrImage(qrCardKey);
    if (bytes == null) {
      throw Exception('Could not capture QR image');
    }

    await SharePlus.instance.share(
      ShareParams(
        files: [
          XFile.fromData(
            bytes,
            mimeType: 'image/png',
            name: 'water_bill_qr.png',
          ),
        ],
        text: caption,
      ),
    );
  }

  static Future<Uint8List?> _captureQrImage(GlobalKey qrCardKey) async {
    try {
      final boundary =
          qrCardKey.currentContext?.findRenderObject()
              as RenderRepaintBoundary?;
      if (boundary == null) return null;
      final image = await boundary.toImage(pixelRatio: 3.0);
      final byteData = await image.toByteData(format: ui.ImageByteFormat.png);
      return byteData?.buffer.asUint8List();
    } catch (_) {
      return null;
    }
  }
}
