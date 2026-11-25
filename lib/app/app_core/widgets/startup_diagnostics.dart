import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:water_bill_manager/app/app_core/utility/startup_report.dart';

/// Surfaces [StartupReport] in the UI when a startup step failed.
///
/// Wrapped around the app through MaterialApp.builder, so it sits above every
/// route and survives navigation. Deliberately built from bare Material
/// widgets and literal colours rather than AppTheme or any provider: this has
/// to render in exactly the situation where the rest of the app's setup may
/// not have worked.
///
/// The sheet opens itself once, the first time a problem is recorded — the
/// failures worth catching here happen on a tester's device, where nobody is
/// watching a console and a banner is easy to miss.
class StartupDiagnostics extends StatefulWidget {
  const StartupDiagnostics({super.key, required this.child});

  final Widget child;

  @override
  State<StartupDiagnostics> createState() => _StartupDiagnosticsState();
}

class _StartupDiagnosticsState extends State<StartupDiagnostics> {
  final _report = StartupReport.instance;
  bool _opened = false;

  @override
  void initState() {
    super.initState();
    _report.addListener(_onReportChanged);
    WidgetsBinding.instance.addPostFrameCallback((_) => _onReportChanged());
  }

  @override
  void dispose() {
    _report.removeListener(_onReportChanged);
    super.dispose();
  }

  void _onReportChanged() {
    if (!mounted || _opened || !_report.hasProblem) return;
    _opened = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _open();
    });
  }

  void _open() {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const _ReportSheet(),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        widget.child,
        // Only ever present when something actually went wrong, so a healthy
        // build shows nothing at all.
        Positioned(
          left: 0,
          right: 0,
          bottom: 0,
          child: AnimatedBuilder(
            animation: _report,
            builder: (context, _) {
              if (!_report.hasProblem) return const SizedBox.shrink();
              return SafeArea(
                top: false,
                child: Material(
                  color: Colors.transparent,
                  child: InkWell(
                    onTap: _open,
                    child: Container(
                      width: double.infinity,
                      color: const Color(0xFFB3261E),
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 10,
                      ),
                      child: const Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: Colors.white,
                            size: 18,
                          ),
                          SizedBox(width: 10),
                          Expanded(
                            child: Text(
                              'Startup problem detected — tap to view and send',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 13,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              );
            },
          ),
        ),
      ],
    );
  }
}

class _ReportSheet extends StatelessWidget {
  const _ReportSheet();

  @override
  Widget build(BuildContext context) {
    final text = StartupReport.instance.format();

    return DraggableScrollableSheet(
      initialChildSize: 0.85,
      minChildSize: 0.5,
      maxChildSize: 0.95,
      builder: (context, scrollController) => Container(
        decoration: const BoxDecoration(
          color: Color(0xFF1C1B1F),
          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
        ),
        child: Column(
          children: [
            const SizedBox(height: 10),
            Container(
              width: 36,
              height: 4,
              decoration: BoxDecoration(
                color: Colors.white24,
                borderRadius: BorderRadius.circular(2),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 16, 20, 4),
              child: Text(
                'Startup report',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 18,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
            const Padding(
              padding: EdgeInsets.fromLTRB(20, 0, 20, 12),
              child: Text(
                'Send this to the developer.',
                style: TextStyle(color: Colors.white60, fontSize: 13),
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                controller: scrollController,
                padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
                child: SelectableText(
                  text,
                  style: const TextStyle(
                    color: Color(0xFFD7D7DB),
                    fontFamily: 'monospace',
                    fontSize: 11.5,
                    height: 1.45,
                  ),
                ),
              ),
            ),
            SafeArea(
              top: false,
              child: Padding(
                padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
                child: Row(
                  children: [
                    Expanded(
                      child: OutlinedButton.icon(
                        onPressed: () async {
                          await Clipboard.setData(ClipboardData(text: text));
                          if (!context.mounted) return;
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(content: Text('Report copied')),
                          );
                        },
                        icon: const Icon(Icons.copy_rounded, size: 18),
                        label: const Text('Copy'),
                        style: OutlinedButton.styleFrom(
                          foregroundColor: Colors.white,
                          side: const BorderSide(color: Colors.white24),
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: FilledButton.icon(
                        // The whole point of the sheet: one tap to get the
                        // report off the tester's phone and into a chat.
                        onPressed: () => SharePlus.instance.share(
                          ShareParams(
                            text: text,
                            subject: 'Water Bill Manager startup report',
                          ),
                        ),
                        icon: const Icon(Icons.ios_share_rounded, size: 18),
                        label: const Text('Send'),
                        style: FilledButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
