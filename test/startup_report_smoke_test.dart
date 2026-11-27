import 'package:flutter_test/flutter_test.dart';
import 'package:water_bill_manager/app/app_core/utility/startup_report.dart';

/// Guards the one thing that has to work when nothing else does: a startup
/// failure being recorded in a form a tester can read off their screen.
void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test('records every outcome and renders them into the report', () async {
    final report = StartupReport.instance;

    await report.run('PDF fonts', () async {});
    await report.run(
      'Firebase init',
      () async => throw Exception('SERVICE_NOT_AVAILABLE'),
    );
    await report.run(
      'FCM token',
      () => Future<void>.delayed(const Duration(seconds: 5)),
      timeout: const Duration(milliseconds: 60),
    );
    report.skip('Push notifications', 'Firebase init did not succeed');
    report.device = {'model': 'Redmi Note 10', 'playServices': 'MISSING'};

    expect(report.hasProblem, isTrue);

    final text = report.format();
    expect(text, contains('[OK] PDF fonts'));
    expect(text, contains('[FAILED] Firebase init'));
    expect(text, contains('SERVICE_NOT_AVAILABLE'));
    expect(text, contains('[SKIPPED] Push notifications'));
    expect(text, contains('playServices: MISSING'));
    // A hung step has to name itself as hung, not as a plain failure, and
    // not with a truncated "0s".
    expect(text, contains('[TIMED OUT] FCM token'));
    expect(text, contains('no response after 60ms'));
    // The first failure's stack is what pins down where it came from.
    expect(text, contains('STACK (Firebase init)'));
  });

  test('a runtime error is reported but never raises the banner', () async {
    final report = StartupReport.instance
      ..steps.clear()
      ..device = {};
    await report.run('PDF fonts', () async {});
    report.note('UI build error', Exception('RenderFlex overflowed'));

    // The whole point of scoping: a cosmetic error mid-session must not tell
    // a real user their app failed to start.
    expect(report.hasProblem, isFalse);

    // But it still has to reach the developer when the report is sent.
    final text = report.format();
    expect(text, contains('RUNTIME ERRORS (after startup)'));
    expect(text, contains('RenderFlex overflowed'));
    // And it must not be mixed in with the startup steps.
    final startup = text.split('RUNTIME ERRORS').first;
    expect(startup, isNot(contains('RenderFlex overflowed')));
  });

  test('a startup failure still raises the banner', () async {
    final report = StartupReport.instance
      ..steps.clear()
      ..device = {};
    await report.run('FCM token', () async => throw Exception('no network'));

    expect(report.hasProblem, isTrue);
  });

  test('a clean startup reports no problem', () async {
    final report = StartupReport.instance
      ..steps.clear()
      ..device = {};
    await report.run('PDF fonts', () async {});

    expect(report.hasProblem, isFalse);
    expect(report.format(), contains('[OK] PDF fonts'));
  });
}
