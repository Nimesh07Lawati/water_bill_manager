import 'dart:async';
import 'dart:io' show Platform;

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';

/// Outcome of a single startup step.
enum StepStatus {
  running,
  ok,

  /// Threw. [StartupStep.error] holds what.
  failed,

  /// Never came back. This is the one a plain try/catch cannot see, and the
  /// reason every guarded step carries a timeout.
  timedOut,

  /// Not attempted, because something it depends on failed first.
  skipped,
}

class StartupStep {
  StartupStep(this.name, {this.isStartupStep = true});

  final String name;

  /// False for anything recorded by [StartupReport.note] — a widget build
  /// error or a stray async error, which happens during normal use rather
  /// than during bring-up. Still written into the report, but deliberately
  /// not allowed to raise the banner: a one-off cosmetic error mid-session
  /// is not a reason to tell a real user their app failed to start.
  final bool isStartupStep;
  StepStatus status = StepStatus.running;
  Object? error;
  StackTrace? stack;
  Duration? elapsed;

  String get _mark => switch (status) {
    StepStatus.running => '…',
    StepStatus.ok => 'OK',
    StepStatus.failed => 'FAILED',
    StepStatus.timedOut => 'TIMED OUT',
    StepStatus.skipped => 'SKIPPED',
  };

  bool get isProblem =>
      status == StepStatus.failed || status == StepStatus.timedOut;

  String format() {
    final time = elapsed == null ? '' : ' (${elapsed!.inMilliseconds}ms)';
    final line = '[$_mark] $name$time';
    if (error == null) return line;
    return '$line\n      ↳ $error';
  }
}

/// A record of what happened during startup, readable from inside the app.
///
/// Exists because a failure before the first frame has no way to report
/// itself: the Android launch window stays up and the app reads as blank, so
/// there is nothing on screen to describe the problem and no console to print
/// to on a tester's phone. Every step is recorded here instead, and
/// StartupDiagnostics surfaces it in the UI when something went wrong.
///
/// A [ChangeNotifier] rather than a plain list because the steps that are
/// most likely to fail — the ones touching Play Services — now run *after*
/// runApp, so the UI has to pick up their outcome as it lands.
class StartupReport extends ChangeNotifier {
  StartupReport._();
  static final StartupReport instance = StartupReport._();

  static const _channel = MethodChannel('water_bill_manager/diagnostics');

  final List<StartupStep> steps = [];

  /// Device facts gathered natively — model, Android version, and above all
  /// whether Google Play Services is actually present and usable.
  Map<String, String> device = {};

  /// Drives the on-screen banner, so it is scoped to bring-up only. The
  /// async messaging steps count even though they run after the first frame:
  /// an FCM call that hangs is exactly what this exists to catch.
  bool get hasProblem =>
      steps.any((step) => step.isStartupStep && step.isProblem);

  /// Errors recorded after bring-up. Reported, but never shown unprompted.
  Iterable<StartupStep> get _runtimeErrors =>
      steps.where((step) => !step.isStartupStep);

  /// Runs [body] as a named step, recording the outcome either way.
  ///
  /// Never rethrows: the caller decides what a failure means from the
  /// returned bool, and startup continues regardless.
  Future<bool> run(
    String name,
    Future<void> Function() body, {
    Duration timeout = const Duration(seconds: 12),
  }) async {
    final step = StartupStep(name);
    steps.add(step);
    notifyListeners();

    final watch = Stopwatch()..start();
    try {
      await body().timeout(timeout);
      step.status = StepStatus.ok;
      return true;
    } on TimeoutException {
      step.status = StepStatus.timedOut;
      step.error = 'no response after ${_describe(timeout)}';
      return false;
    } catch (error, stack) {
      step.status = StepStatus.failed;
      step.error = error;
      step.stack = stack;
      return false;
    } finally {
      step.elapsed = watch.elapsed;
      notifyListeners();
    }
  }

  /// Sub-second timeouts would read as "0s" through [Duration.inSeconds].
  static String _describe(Duration d) =>
      d.inSeconds >= 1 ? '${d.inSeconds}s' : '${d.inMilliseconds}ms';

  void skip(String name, String why) {
    steps.add(
      StartupStep(name)
        ..status = StepStatus.skipped
        ..error = why,
    );
    notifyListeners();
  }

  /// Records something that went wrong after startup — an error thrown while
  /// building the UI, or an unhandled async error.
  void note(String name, Object error, [StackTrace? stack]) {
    steps.add(
      StartupStep(name, isStartupStep: false)
        ..status = StepStatus.failed
        ..error = error
        ..stack = stack,
    );
    notifyListeners();
  }

  Future<void> loadDeviceInfo() async {
    try {
      final info = await _channel
          .invokeMapMethod<String, String>('deviceInfo')
          .timeout(const Duration(seconds: 5));
      device = info ?? {};
    } catch (error) {
      // Non-fatal: the step list is still worth having without it.
      device = {'lookup failed': '$error'};
    }
    notifyListeners();
  }

  /// The whole report as plain text, for copying or sharing.
  String format() {
    final buffer = StringBuffer()
      ..writeln('WATER BILL MANAGER — STARTUP REPORT')
      ..writeln(DateTime.now().toString())
      ..writeln('mode: ${kReleaseMode ? 'release' : 'debug'}')
      ..writeln(
        'os: ${Platform.operatingSystem} '
        '${Platform.operatingSystemVersion}',
      )
      ..writeln();

    buffer.writeln('DEVICE');
    if (device.isEmpty) {
      buffer.writeln('  (not read)');
    } else {
      device.forEach((key, value) => buffer.writeln('  $key: $value'));
    }

    buffer
      ..writeln()
      ..writeln('STARTUP STEPS');
    for (final step in steps.where((step) => step.isStartupStep)) {
      buffer.writeln('  ${step.format()}');
    }

    if (_runtimeErrors.isNotEmpty) {
      buffer
        ..writeln()
        ..writeln('RUNTIME ERRORS (after startup)');
      for (final step in _runtimeErrors) {
        buffer.writeln('  ${step.format()}');
      }
    }

    // Startup failures first, since those are the ones under investigation.
    final firstFailure =
        steps.where((s) => s.isStartupStep && s.isProblem).firstOrNull ??
        _runtimeErrors.where((s) => s.isProblem).firstOrNull;
    if (firstFailure?.stack != null) {
      buffer
        ..writeln()
        ..writeln('STACK (${firstFailure!.name})')
        ..writeln(
          firstFailure.stack
              .toString()
              .trimRight()
              .split('\n')
              .take(15)
              .join('\n'),
        );
    }

    return buffer.toString();
  }
}
