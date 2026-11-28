import 'package:flutter/services.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/widgets/elite_space_logo.dart';

class SplashScreen extends ConsumerStatefulWidget {
  const SplashScreen({super.key});

  @override
  ConsumerState<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends ConsumerState<SplashScreen>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;
  late final Animation<double> _fadeIn;
  late final Animation<Offset> _slideUp;

  @override
  void initState() {
    super.initState();

    SystemChrome.setSystemUIOverlayStyle(
      const SystemUiOverlayStyle(
        statusBarColor: Colors.transparent,
        statusBarIconBrightness: Brightness.light,
      ),
    );

    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    );
    _fadeIn = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
    _slideUp = Tween<Offset>(
      begin: const Offset(0, 0.12),
      end: Offset.zero,
    ).animate(CurvedAnimation(parent: _controller, curve: Curves.easeOut));
    _controller.forward();

    // Defer navigation until after the first frame is built.
    WidgetsBinding.instance.addPostFrameCallback((_) => _bootstrap());
  }

  Future<void> _bootstrap() async {
    // Run the stored-token check and the minimum splash delay concurrently,
    // so a fast token check doesn't make the splash feel like it flickers.
    await Future.wait([
      ref.read(authNotifierProvider.notifier).restoreSession(),
      Future<void>.delayed(const Duration(seconds: 2)),
    ]);

    if (!mounted) return;

    final state = ref.read(authNotifierProvider);

    switch (state) {
      case AuthAuthenticated(:final session):
        final role = session.claims.role;
        if (role == 'khaneypaniadmin') {
          context.go(AppRoutes.adminHome);
        } else if (role == 'meteruser') {
          context.go(AppRoutes.employeeHome);
        } else {
          context.go(AppRoutes.login);
        }
      default:
        context.go(AppRoutes.login);
    }
  }

  // --- Firebase bootstrap, kept for reference / future Firebase restore.
  // --- FirebaseAuth persisted the session itself, so restoreSession() only
  // --- read auth.currentUser and no splash delay was needed. ---
  // switch (state) {
  //   case AuthAuthenticated(:final user):
  //     if (user.role == 'khaneypaniadmin') {
  //       context.go(AppRoutes.adminHome);
  //     } else if (user.role == 'meteruser') {
  //       context.go(AppRoutes.employeeHome);
  //     } else {
  //       context.go(AppRoutes.login);
  //     }
  //   default:
  //     context.go(AppRoutes.login);
  // }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      backgroundColor: theme.colorScheme.primary,
      body: SafeArea(
        child: FadeTransition(
          opacity: _fadeIn,
          child: SlideTransition(
            position: _slideUp,
            child: SizedBox(
              width: double.infinity,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  const Spacer(flex: 3),
                  // The brand mark rather than a generic water drop, on the
                  // same round badge the login hero uses so the two screens
                  // hand off to each other without the logo changing shape.
                  //
                  // The mark carries its own navy coin, so the container
                  // around it reads as a rim, not a backdrop: it is sized to
                  // leave an even 8px of the translucent ring showing. The
                  // earlier 84-in-110 pairing left a 13px gap wide enough to
                  // look like the logo had been dropped in loose.
                  Container(
                    width: 124,
                    height: 124,
                    padding: const EdgeInsets.all(8),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.15),
                      shape: BoxShape.circle,
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.25),
                        width: 1,
                      ),
                    ),
                    child: const Center(
                      child: EliteSpaceLogo(size: 108),
                    ),
                  ),
                  const SizedBox(height: 28),
                  Text(
                    'Water Bill Manager',
                    style: theme.textTheme.headlineSmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 10),
                  Text(
                    'Manage your water bills easily',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: Colors.white.withValues(alpha: 0.7),
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 6),
                  // Attribution, dimmer than the tagline above it so the
                  // stack still reads title - tagline - credit. Wording
                  // matches the same line on the help & support page.
                  Text(
                    'Developed by EliteSpace',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.5),
                      letterSpacing: 0.3,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const Spacer(flex: 3),
                  SizedBox(
                    width: 22,
                    height: 22,
                    child: CircularProgressIndicator(
                      strokeWidth: 2.5,
                      valueColor: AlwaysStoppedAnimation<Color>(
                        Colors.white.withValues(alpha: 0.8),
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Text(
                    'Loading...',
                    style: theme.textTheme.bodySmall?.copyWith(
                      color: Colors.white.withValues(alpha: 0.5),
                    ),
                  ),
                  const Spacer(flex: 1),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
