import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/model/staff_model.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/data/meter_reading_repo.dart';
import 'package:water_bill_manager/app/employee/features/meter_reading/meter_reading_prefill.dart';
import 'package:water_bill_manager/app/employee/core/widgets/permission_denied_view.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/employee/features/home/data/household_repo.dart';
import 'package:water_bill_manager/app/comitee/features/khaneypani_staff/data/data_source/staff_repo.dart'; // update path
import 'package:water_bill_manager/app/app_core/utility/household_qr.dart';
import 'package:image_picker/image_picker.dart';

class QrScannerPage extends ConsumerStatefulWidget {
  const QrScannerPage({super.key});

  @override
  ConsumerState<QrScannerPage> createState() => _ScanBillPageState();
}

class _ScanBillPageState extends ConsumerState<QrScannerPage>
    with WidgetsBindingObserver {
  final MobileScannerController _controller = MobileScannerController();
  final _permissionService = const PermissionService();
  final ImagePicker _picker = ImagePicker();

  PermissionResult? _permissionResult;
  bool _hasScanned = false;
  bool _torchOn = false;

  /// Non-null while a blocking step is in flight — decoding a picked
  /// image, or resolving household + last reading after a scan. Doubles as
  /// the label shown on the overlay and as the guard that stops a second
  /// gallery pick from racing the first.
  String? _busyMessage;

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
      _busyMessage = null;
    });
    _startCamera();
  }

  /// Restarting is only meaningful when the live preview is actually up.
  /// After a gallery-only scan (camera denied) there is no session to
  /// resume, and starting one would throw.
  Future<void> _startCamera() async {
    if (_permissionResult != PermissionResult.granted) return;
    try {
      await _controller.start();
    } catch (_) {
      // Camera already running, or unavailable — nothing to recover.
    }
  }

  void _showMessage(String message) {
    if (!mounted) return;
    ScaffoldMessenger.of(
      context,
    ).showSnackBar(SnackBar(content: Text(message)));
  }

  /// Scans a QR out of a photo the user picks from the gallery, the way
  /// eSewa and the mobile banking apps do it — for screenshotted bills, or
  /// a QR that was shared over chat rather than printed.
  ///
  /// Deliberately reachable even when the camera permission was denied:
  /// `analyzeImage` runs the decoder over a file and never touches the
  /// camera, so a user who refused camera access can still complete a
  /// reading. `image_picker` goes through the system photo picker, which
  /// needs no gallery permission of its own on current Android/iOS.
  Future<void> _pickFromGallery() async {
    if (_busyMessage != null) return;

    final XFile? picked;
    try {
      picked = await _picker.pickImage(source: ImageSource.gallery);
    } catch (_) {
      _showMessage('Could not open the gallery.');
      return;
    }

    // Null means the user backed out of the picker — not an error.
    if (picked == null || !mounted) return;

    // Gate the live detector while we work on the file, so a QR drifting
    // through the viewfinder cannot fire a second navigation.
    setState(() {
      _hasScanned = true;
      _busyMessage = 'Reading QR from image...';
    });
    try {
      await _controller.stop();
    } catch (_) {
      // Not running (camera denied) — nothing to stop.
    }

    BarcodeCapture? capture;
    try {
      capture = await _controller.analyzeImage(picked.path);
    } catch (_) {
      // Includes the iOS Simulator, where image analysis is unsupported.
      capture = null;
    }

    if (!mounted) return;

    final rawValue = capture?.barcodes
        .where((b) => b.rawValue != null && b.rawValue!.isNotEmpty)
        .firstOrNull
        ?.rawValue;

    if (rawValue == null) {
      _showMessage('No QR code found in that image. Try a clearer photo.');
      _resetScanner();
      return;
    }

    await _openMeterReading(rawValue);
  }

  /// The QR carries only a household id — see [HouseholdQr] for the
  /// payload format and why it holds nothing else. From that id we
  /// resolve the household (for name/meter number), the last recorded
  /// reading (its currentReading becomes the new previousReading, and
  /// its staffId resolves the staff who took it), and the current
  /// per-unit rate, all through the app's own Firestore repositories.
  /// We land directly on the add reading form pre-filled, skipping the
  /// separate list screen.
  Future<void> _openMeterReading(String rawValue) async {
    final householdId = HouseholdQr.tryDecode(rawValue);

    if (householdId == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Invalid QR code. Please scan a valid household QR.'),
        ),
      );
      _resetScanner();
      return;
    }

    setState(() => _busyMessage = 'Loading household details...');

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
    setState(() => _busyMessage = null);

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
          // Kept outside the permission check on purpose: picking an image
          // needs no camera, so this stays usable on the denied screens too.
          IconButton(
            icon: const Icon(Icons.photo_library_outlined, color: Colors.white),
            tooltip: 'Scan QR from gallery',
            onPressed: _pickFromGallery,
          ),
        ],
      ),
      body: Stack(
        children: [
          switch (_permissionResult) {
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
                  bottom: 48,
                  left: 24,
                  right: 24,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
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
                      const SizedBox(height: 16),
                      _GalleryButton(onPressed: _pickFromGallery),
                    ],
                  ),
                ),
              ],
            ),
            PermissionResult.denied => _deniedView(
              theme,
              isPermanent: false,
            ),
            PermissionResult.permanentlyDenied => _deniedView(
              theme,
              isPermanent: true,
            ),
          },
          if (_busyMessage != null)
            Container(
              color: Colors.black54,
              child: Center(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircularProgressIndicator(color: Colors.white),
                    const SizedBox(height: 12),
                    Text(
                      _busyMessage!,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 13,
                      ),
                    ),
                  ],
                ),
              ),
            ),
        ],
      ),
    );
  }

  /// The camera is unavailable, but a saved or screenshotted QR is still a
  /// perfectly good way in — so the gallery route is offered right here
  /// rather than leaving this a dead end.
  Widget _deniedView(ThemeData theme, {required bool isPermanent}) {
    return ColoredBox(
      color: theme.scaffoldBackgroundColor,
      child: Stack(
        children: [
          PermissionDeniedView(
            isPermanent: isPermanent,
            permissionLabel: 'Camera',
            onRetry: _requestPermission,
            onOpenSettings: isPermanent ? _permissionService.openSettings : null,
          ),
          Positioned(
            bottom: 32,
            left: 32,
            right: 32,
            child: TextButton.icon(
              onPressed: _pickFromGallery,
              icon: const Icon(Icons.photo_library_outlined, size: 18),
              label: const Text('Scan a QR from an image instead'),
            ),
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

/// Pill-shaped "pick an image" action that sits over the live preview,
/// matching the placement users already know from the wallet apps.
class _GalleryButton extends StatelessWidget {
  final VoidCallback onPressed;
  const _GalleryButton({required this.onPressed});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      onPressed: onPressed,
      icon: const Icon(Icons.photo_library_outlined, size: 18),
      label: const Text('Upload from Gallery'),
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.white,
        foregroundColor: Colors.black87,
        padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 12),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(24),
        ),
      ),
    );
  }
}
