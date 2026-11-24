import 'package:firebase_core/firebase_core.dart';
import 'package:water_bill_manager/app/app_core/utility/app_log.dart';
import 'package:firebase_messaging/firebase_messaging.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/providers/notification_services.dart';
import 'package:water_bill_manager/app/app_core/providers/theme_mode_providers.dart';
import 'package:water_bill_manager/app/app_core/constants/theme/pdf_fonts.dart';
import 'package:water_bill_manager/app/app_core/features/chat/presentation/chat_providers.dart';
import 'package:water_bill_manager/firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Primes the PDF font cache so the synchronous report builders in
  // report_pdf.dart have a theme to render with.
  await PdfFonts.ensureLoaded();

  // Firebase backs the real-time chat only — sign-in still goes through the
  // REST API. See ChatRepository.ensureSignedIn for how the two identities
  // are bridged.
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);

  // Must be registered before runApp.
  FirebaseMessaging.onBackgroundMessage(firebaseMessagingBackgroundHandler);

  final container = ProviderContainer();

  // Send a "route" key in the FCM data payload, e.g. "/bills".
  NotificationService.instance.onNotificationTap = (data) {
    final route = data['route'] as String?;
    if (route == null || route.isEmpty) return;
    container.read(appRouterProvider).go(route);
  };

  await NotificationService.instance.init();
  AppLog.info('FCM token ${await NotificationService.instance.getToken()}');

  runApp(UncontrolledProviderScope(container: container, child: const MyApp()));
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
