import 'package:water_bill_manager/app/app_core/widgets/app_bottom_sheet.dart';
import 'package:water_bill_manager/app/employee/presentation/widgets/permission_denied_view.dart';
import 'package:water_bill_manager/app/app_core/extension/import_extension.dart';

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
      useSafeArea: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
      ),
      builder: (_) => AppBottomSheet(
        data: data,
        onRescan: () {
          Navigator.pop(context);
          setState(() => _hasScanned = false);
          _controller.start();
        },
        onConfirm: () {
          Navigator.pop(context);
          _openMeterReading(data);
        },
      ),
    );
  }

  /// The QR encodes the full API URL used to fetch a household's meter
  /// reading, e.g.
  /// ".../KhaneyPaniHouseHolds/MeterReading?HouseHoldId=<uuid>".
  /// We don't call that URL directly — we just pull the id out of it and
  /// let the app's own repository fetch the reading, so it goes through
  /// the normal auth headers / base URL / error handling.
  void _openMeterReading(String rawValue) {
    final uri = Uri.tryParse(rawValue);
    final householdId = uri?.queryParameters['HouseHoldId'];

    if (uri == null || householdId == null || householdId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid QR code. Please scan a valid household QR.'),
        ),
      );
      setState(() => _hasScanned = false);
      _controller.start();
      return;
    }

    if (!mounted) return;
    context.pop(); // pop scanner page

    context.push(
      AppRoutes.employeeMeterReadingList, // update to your actual route name
      extra: householdId,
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
