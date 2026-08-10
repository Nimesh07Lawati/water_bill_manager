import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/meter_reading_prefill.dart';
import 'package:water_bill_manager/app/employee/core/widgets/permission_denied_view.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/data_source/staff_repo.dart'; // update path
// update path

class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key});

  @override
  ConsumerState<QrScannerPage> createState() => _ScanBillPageState();
}

class _ScanBillPageState extends ConsumerState<QrScannerPage>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController();
  final _permissionService = const PermissionService();

  PermissionResult? _permissionResult;
  bool _hasScanned = false;
  bool _torchOn = false;

  /// True while resolving household + last reading after a scan, before
  /// navigating to the add-reading form.
  bool _isResolving = false;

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

    _openMeterReading(barcode!.rawValue!);
  }

  void _resetScanner() {
    if (!mounted) return;
    setState(() {
      _hasScanned = false;
      _isResolving = false;
    });
    _controller.start();
  }

  /// The QR encodes the full API URL used to fetch a household's meter
  /// reading, e.g.
  /// ".../KhaneyPaniHouseHolds/MeterReading?HouseHoldId=<uuid>".
  /// We don't call that URL directly — we pull the id out of it, then
  /// resolve the household (for name/meter number), the last recorded
  /// reading (its currentReading becomes the new previousReading, and
  /// its staffId resolves the staff who took it), and the current
  /// per-unit rate, all through the app's own repositories, so it goes
  /// through the normal auth headers / base URL / error handling. We
  /// land directly on the add reading form pre-filled, skipping the
  /// separate list screen.
  Future<void> _openMeterReading(String rawValue) async {
    final uri = Uri.tryParse(rawValue);
    final householdId = uri?.queryParameters['HouseHoldId'];

    if (uri == null || householdId == null || householdId.isEmpty) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid QR code. Please scan a valid household QR.'),
        ),
      );
      _resetScanner();
      return;
    }

    setState(() => _isResolving = true);

    final household = await ref.read(householdByIdProvider(householdId).future);

    if (household == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Could not find a household for this QR code.'),
        ),
      );
      _resetScanner();
      return;
    }

    // No prior reading is a normal case (first-ever entry for this
    // household) — falls back to 0 rather than failing the flow.
    double previousReading = 0;
    double amountPerUnit = 0;
    try {
      final transactionDetails = await ref.read(
        transactionDetailsByHouseholdProvider(householdId).future,
      );
      previousReading = transactionDetails.previousReading;
      amountPerUnit = transactionDetails.amountPerUnit;
    } catch (_) {
      previousReading = 0;
      amountPerUnit = 0;
    }

    // Resolve the staff who took the last reading, so the staff field
    // can be locked too. Any failure here (no prior reading, staff not
    // found in the fetched page, etc.) just leaves staff selectable —
    // it never blocks the flow.
    StaffModel? staff;
    try {
      final meterReading = await ref.read(
        meterReadingByHouseholdProvider(householdId).future,
      );
      final staffResult = await ref
          .read(staffRepositoryProvider)
          .getStaffById(meterReading.staffId);
      staff = staffResult.fold((_) => null, (s) => s);
    } catch (_) {
      staff = null;
    }

    if (!mounted) return;
    setState(() => _isResolving = false);

    context.pop(); // pop scanner page

    context.push(
      AppRoutes.employeeAddMeterReading, // update to your actual route name
      extra: MeterReadingPrefill(
        household: household,
        previousReading: previousReading,
        amountPerUnit: amountPerUnit,
        staff: staff,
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
            if (_isResolving)
              Container(
                color: Colors.black54,
                child: const Center(
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      CircularProgressIndicator(color: Colors.white),
                      SizedBox(height: 12),
                      Text(
                        'Loading household details...',
                        style: TextStyle(color: Colors.white, fontSize: 13),
                      ),
                    ],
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

    final dimPaint = Paint()..color = Colors.black.withValues(alpha: 0.55);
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
