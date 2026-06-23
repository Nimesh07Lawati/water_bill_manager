import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:mobile_scanner/mobile_scanner.dart';
import 'package:water_bill_manager/app/employee/core/constants/routes/app_routes.dart';
import 'package:water_bill_manager/app/employee/core/services/permission_services.dart';
import 'package:water_bill_manager/app/employee/presentation/screens/create_bill_args.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/permission_denied_view.dart';

class QrScannerPage extends StatefulWidget {
  const QrScannerPage({super.key});

  @override
  State<QrScannerPage> createState() => _ScanBillPageState();
}

class _ScanBillPageState extends State<QrScannerPage>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController();
  final _permissionService = const PermissionService();

  PermissionResult? _permissionResult;
  bool _hasScanned = false;
  bool _torchOn = false;

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addObserver(this);
    _requestPermission();
  }

  @override
  void dispose() {
    WidgetsBinding.instance.removeObserver(this);
    _controller.dispose();
    super.dispose();
  }

  @override
  void didChangeAppLifecycleState(AppLifecycleState state) {
    if (state == AppLifecycleState.resumed &&
        _permissionResult == PermissionResult.permanentlyDenied) {
      _requestPermission();
    }
  }

  Future<void> _requestPermission() async {
    final result = await _permissionService.request(AppPermission.camera);
    if (!mounted) return;
    setState(() => _permissionResult = result);
  }

  void _onDetect(BarcodeCapture capture) {
    if (_hasScanned) return;
    final barcode = capture.barcodes.firstOrNull;
    if (barcode?.rawValue == null) return;

    setState(() => _hasScanned = true);
    _controller.stop();
    _showResultSheet(barcode!.rawValue!);
  }

  void _showResultSheet(String data) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => _ScannedResultSheet(
        data: data,
        onRescan: () {
          Navigator.pop(context);
          setState(() => _hasScanned = false);
          _controller.start();
        },
        onConfirm: () {
          Navigator.pop(context); // close bottom sheet
          _openCreateBill(data);
        },
      ),
    );
  }

  void _openCreateBill(String rawJson) {
    Map<String, dynamic> parsed;
    try {
      parsed = jsonDecode(rawJson) as Map<String, dynamic>;
    } catch (_) {
      // Not valid JSON — show error and allow rescan
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid QR code. Please scan a valid bill QR.'),
        ),
      );
      setState(() => _hasScanned = false);
      _controller.start();
      return;
    }

    if (!mounted) return;
    context.pop(); // pop scanner page

    context.push(
      AppRoutes.employeeCreateBill,
      extra: CreateBillArgs(
        customerName: parsed['customerName'] as String?,
        meterNumber: parsed['meterNumber'] as String?,
        billMonth: parsed['billMonth'] as String?,
        previousReading: parsed['previousReading'] as int?,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: Colors.black,
      appBar: AppBar(
        backgroundColor: Colors.black,
        foregroundColor: Colors.white,
        title: const Text('Scan Bill QR'),
        actions: [
          if (_permissionResult == PermissionResult.granted)
            IconButton(
              icon: Icon(
                _torchOn ? Icons.flash_on : Icons.flash_off,
                color: Colors.white,
              ),
              onPressed: () {
                _controller.toggleTorch();
                setState(() => _torchOn = !_torchOn);
              },
            ),
        ],
      ),
      body: switch (_permissionResult) {
        null => const Center(
          child: CircularProgressIndicator(color: Colors.white),
        ),
        PermissionResult.granted => Stack(
          children: [
            MobileScanner(controller: _controller, onDetect: _onDetect),
            CustomPaint(
              size: MediaQuery.of(context).size,
              painter: _ScannerOverlayPainter(
                borderColor: theme.colorScheme.primary,
              ),
            ),
            Positioned(
              bottom: 60,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                    vertical: 10,
                  ),
                  decoration: BoxDecoration(
                    color: Colors.black54,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: const Text(
                    'Align the QR code within the frame',
                    style: TextStyle(color: Colors.white, fontSize: 13),
                  ),
                ),
              ),
            ),
          ],
        ),
        PermissionResult.denied => ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: PermissionDeniedView(
            isPermanent: false,
            permissionLabel: 'Camera',
            onRetry: _requestPermission,
          ),
        ),
        PermissionResult.permanentlyDenied => ColoredBox(
          color: theme.scaffoldBackgroundColor,
          child: PermissionDeniedView(
            isPermanent: true,
            permissionLabel: 'Camera',
            onRetry: _requestPermission,
            onOpenSettings: _permissionService.openSettings,
          ),
        ),
      },
    );
  }
}

/// Bottom sheet shown after a successful scan
class _ScannedResultSheet extends StatelessWidget {
  final String data;
  final VoidCallback onRescan;
  final VoidCallback onConfirm;

  const _ScannedResultSheet({
    required this.data,
    required this.onRescan,
    required this.onConfirm,
  });

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Padding(
      padding: EdgeInsets.fromLTRB(
        24,
        24,
        24,
        MediaQuery.of(context).viewInsets.bottom + 24,
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Center(
            child: Container(
              width: 40,
              height: 4,
              decoration: BoxDecoration(
                color: theme.colorScheme.outline.withOpacity(0.3),
                borderRadius: BorderRadius.circular(2),
              ),
            ),
          ),

          const SizedBox(height: 20),

          Row(
            children: [
              Container(
                padding: const EdgeInsets.all(10),
                decoration: BoxDecoration(
                  color: theme.colorScheme.primary.withOpacity(0.12),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  Icons.qr_code_2,
                  color: theme.colorScheme.primary,
                  size: 24,
                ),
              ),
              const SizedBox(width: 12),
              Text(
                'QR Scanned',
                style: theme.textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),

          const SizedBox(height: 16),

          Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: theme.colorScheme.surface,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(
                color: theme.colorScheme.outline.withOpacity(0.2),
              ),
            ),
            child: Text(
              data,
              style: theme.textTheme.bodySmall?.copyWith(
                fontFamily: 'monospace',
              ),
              maxLines: 4,
              overflow: TextOverflow.ellipsis,
            ),
          ),

          const SizedBox(height: 24),

          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: onRescan,
                  icon: const Icon(Icons.refresh),
                  label: const Text('Re-scan'),
                  style: OutlinedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: onConfirm,
                  icon: const Icon(Icons.check),
                  label: const Text('Use This'),
                  style: ElevatedButton.styleFrom(
                    padding: const EdgeInsets.symmetric(vertical: 14),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

/// Draws the darkened overlay with a clear scan window
class _ScannerOverlayPainter extends CustomPainter {
  final Color borderColor;
  const _ScannerOverlayPainter({required this.borderColor});

  @override
  void paint(Canvas canvas, Size size) {
    const double cutoutSize = 260;
    final Rect cutout = Rect.fromCenter(
      center: Offset(size.width / 2, size.height / 2 - 40),
      width: cutoutSize,
      height: cutoutSize,
    );

    final dimPaint = Paint()..color = Colors.black.withOpacity(0.55);
    final fullRect = Rect.fromLTWH(0, 0, size.width, size.height);
    final path = Path()
      ..addRect(fullRect)
      ..addRRect(RRect.fromRectAndRadius(cutout, const Radius.circular(16)))
      ..fillType = PathFillType.evenOdd;
    canvas.drawPath(path, dimPaint);

    final borderPaint = Paint()
      ..color = borderColor
      ..strokeWidth = 3.5
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round;

    const double cornerLen = 24;
    final double l = cutout.left, t = cutout.top;
    final double r = cutout.right, b = cutout.bottom;
    const double cr = 16;

    // Top-left
    canvas.drawLine(
      Offset(l + cr, t),
      Offset(l + cr + cornerLen, t),
      borderPaint,
    );
    canvas.drawLine(
      Offset(l, t + cr),
      Offset(l, t + cr + cornerLen),
      borderPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(l, t, cr * 2, cr * 2),
      -3.14,
      3.14 / 2,
      false,
      borderPaint,
    );

    // Top-right
    canvas.drawLine(
      Offset(r - cr - cornerLen, t),
      Offset(r - cr, t),
      borderPaint,
    );
    canvas.drawLine(
      Offset(r, t + cr),
      Offset(r, t + cr + cornerLen),
      borderPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(r - cr * 2, t, cr * 2, cr * 2),
      -3.14 / 2,
      3.14 / 2,
      false,
      borderPaint,
    );

    // Bottom-left
    canvas.drawLine(
      Offset(l + cr, b),
      Offset(l + cr + cornerLen, b),
      borderPaint,
    );
    canvas.drawLine(
      Offset(l, b - cr - cornerLen),
      Offset(l, b - cr),
      borderPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(l, b - cr * 2, cr * 2, cr * 2),
      3.14 / 2,
      3.14 / 2,
      false,
      borderPaint,
    );

    // Bottom-right
    canvas.drawLine(
      Offset(r - cr - cornerLen, b),
      Offset(r - cr, b),
      borderPaint,
    );
    canvas.drawLine(
      Offset(r, b - cr - cornerLen),
      Offset(r, b - cr),
      borderPaint,
    );
    canvas.drawArc(
      Rect.fromLTWH(r - cr * 2, b - cr * 2, cr * 2, cr * 2),
      0,
      3.14 / 2,
      false,
      borderPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
