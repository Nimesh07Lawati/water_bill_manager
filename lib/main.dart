import 'dart:async';

import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/foundation.dart' show kDebugMode;
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
import 'package:water_bill_manager/app/app_core/utility/startup_report.dart';
import 'package:water_bill_manager/app/app_core/widgets/startup_diagnostics.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/notification_services.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';
import 'package:water_bill_manager/app/app_core/features/chat/presentation/chat_providers.dart';
import 'package:water_bill_manager/firebase_options.dart';

/// Nothing on the path to [runApp] is allowed to throw or to wait on the
/// network.
///
/// A failure before the first frame has no UI to report itself through: the
/// Android launch window (a 1x1 `drawable/background.png` stretched to fill
/// the screen) just stays up, and the app reads as permanently blank. That is
/// exactly what happened on a tester's device, where the FCM token fetch that
/// used to sit here failed — devices with absent or broken Play Services get
/// SERVICE_NOT_AVAILABLE out of it, and a slow network makes it hang instead.
///
/// So startup is split in two: the steps below, each recorded through
/// [StartupReport] and none of them touching the network, and everything
/// else — which runs after the UI is up, where a failure costs a feature
/// rather than the whole app. Whatever fails, [StartupDiagnostics] can then
/// show it on screen, because by then there is a screen.
void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  final report = StartupReport.instance;
  _installErrorHandlers(report);

  // Local asset reads only. Primes the PDF font cache so the synchronous
  // report builders in report_pdf.dart have a theme to render with; if it
  // fails the `pdf` package falls back to its built-in fonts.
  await report.run('PDF fonts', PdfFonts.ensureLoaded);

  // Firebase backs the real-time chat only — sign-in still goes through the
  // REST API. See ChatRepository.ensureSignedIn for how the two identities
  // are bridged. initializeApp() is local (it reads the options passed to it),
  // but it can still fail on a device whose Play Services are too old, so
  // every Firebase-dependent step below is gated on it succeeding.
  final hasFirebase = await report.run(
    'Firebase init',
    () => Firebase.initializeApp(
      options: DefaultFirebaseOptions.currentPlatform,
    ),
  );

  final container = ProviderContainer();

  if (hasFirebase) {
    // Must be registered before runApp.
    FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

    // Send a "route" key in the FCM data payload, e.g. "/bills".
    NotificationService.instance.onNotificationTap = (data) {
      final route = data['route'] as String?;
      if (route == null || route.isEmpty) return;
      container.read(appRouterProvider).go(route);
    };
  } else {
    report.skip('Push notifications', 'Firebase init did not succeed');
  }

  // Deliberately not awaited, and started only once the UI is on its way up.
  // Reading the device info needs the platform channel, which needs the
  // engine attached to the activity; the messaging calls need Play Services
  // and the network. None of it belongs in front of the first frame.
  unawaited(report.loadDeviceInfo());
  if (hasFirebase) unawaited(_startMessaging(report));

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
}

/// Routes framework and async errors into [report] as well as [AppLog], so a
/// crash is visible on the device rather than only in a console nobody is
/// watching.
void _installErrorHandlers(StartupReport report) {
  final onError = FlutterError.onError;
  FlutterError.onError = (details) {
    AppLog.error('flutter error', details.exception, details.stack);
    report.note('UI build error', details.exception, details.stack);
    onError?.call(details);
  };

  // Errors from futures nobody is awaiting — including the messaging
  // bootstrap below — land here rather than tearing anything down.
  WidgetsBinding.instance.platformDispatcher.onError = (error, stack) {
    AppLog.error('uncaught async error', error, stack);
    report.note('Async error', error, stack);
    return true;
  };
}

/// Push notifications, brought up alongside the running app.
Future<void> _startMessaging(StartupReport report) async {
  // requestPermission() shows the Android 13 POST_NOTIFICATIONS dialog and
  // waits for an answer, so the timeout is generous: a tester reading the
  // dialog is not a failure.
  final ready = await report.run(
    'Notification permission + FCM listeners',
    NotificationService.instance.init,
    timeout: const Duration(seconds: 30),
  );
  if (!ready) {
    report.skip('FCM token', 'messaging init did not succeed');
    return;
  }

  // The token is the step that actually proves Play Services can reach
  // Google. Worth recording on every build — a tester whose push silently
  // never arrives is otherwise indistinguishable from one nobody messaged.
  await report.run('FCM token', () async {
    final token = await NotificationService.instance.getToken();
    if (token == null) throw StateError('FCM returned no token');
    if (kDebugMode) AppLog.info('FCM token $token');
  });
}

class MyApp extends ConsumerWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    // Publishes the signed-in user into the chat directory (and tears the
    // Firebase session down on logout) for as long as the app is running.
    listenChatPresence(ref);

    final locale = ref.watch(localeProvider);
    final router = ref.watch(appRouterProvider);
    final themeMode = ref.watch(themeModeProvider);

    return MaterialApp.router(
      title: 'Water Bill Manager',
      debugShowCheckedModeBanner: false,
      routerConfig: router,
      // Sits above every route, so a failure that lands after the first frame
      // still has somewhere to show up.
      builder: (context, child) =>
          StartupDiagnostics(child: child ?? const SizedBox.shrink()),
      theme: AppTheme.lightTheme,
      darkTheme: AppTheme.darkTheme,
      themeMode: themeMode,
      locale: locale,
      supportedLocales: const [Locale('en'), Locale('ne')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
    );
  }
}
