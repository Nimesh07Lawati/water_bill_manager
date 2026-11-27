import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_provider.dart';
import 'package:water_bill_manager/app/app_core/shared_screens/presnentation/providers/auth_state.dart';
import 'package:water_bill_manager/app/app_core/utility/app_validators.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/elite_space_logo.dart';

class LoginScreen extends ConsumerStatefulWidget {
  const LoginScreen({super.key});

  @override
  ConsumerState<LoginScreen> createState() => _LoginPageState();
}

class _LoginPageState extends ConsumerState<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _isLoading = false;
  bool _rememberMe = false;
  String? _emailError;
  String? _passwordError;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  bool _validate() {
    final emailErr = AppValidators.validateEmail(_emailController.text);
    final passwordErr = AppValidators.validatePassword(
      _passwordController.text,
    );

    setState(() {
      _emailError = emailErr;
      _passwordError = passwordErr;
    });

    return emailErr == null && passwordErr == null;
  }

  Future<void> _login() async {
    if (!_validate()) return;

    setState(() => _isLoading = true);

    await ref
        .read(authNotifierProvider.notifier)
        .login(
          email: _emailController.text.trim(),
          password: _passwordController.text,
        );

    if (!mounted) return;
    setState(() => _isLoading = false);

    final state = ref.read(authNotifierProvider);

    switch (state) {
      case AuthAuthenticated(:final session):
        final role = session.claims.role;
        if (role == 'khaneypaniadmin') {
          context.go(AppRoutes.adminHome);
        } else if (role == 'meteruser') {
          context.go(AppRoutes.employeeHome);
        } else {
          setState(() {
            _emailError = ' ';
            _passwordError = 'Invalid email or password';
          });
        }
      case AuthError(:final message):
        setState(() {
          _emailError = ' ';
          _passwordError = message;
        });
      default:
        break;
    }
  }

  // --- Firebase social sign-in, kept for reference / future Firebase
  // --- restore. The REST API only issues JWTs for email/password, so the
  // --- Google, Facebook and Apple buttons below do nothing when tapped. ---
  // Future<void> _continueWithGoogle() async {
  //   setState(() => _isLoading = true);
  //
  //   await ref.read(authNotifierProvider.notifier).loginWithGoogle();
  //
  //   if (!mounted) return;
  //   setState(() => _isLoading = false);
  //
  //   final state = ref.read(authNotifierProvider);
  //
  //   switch (state) {
  //     case AuthAuthenticated(:final user):
  //       if (user.role == 'khaneypaniadmin') {
  //         context.go(AppRoutes.adminHome);
  //       } else if (user.role == 'meteruser') {
  //         context.go(AppRoutes.employeeHome);
  //       } else {
  //         setState(
  //           () => _passwordError = 'Account not authorized for this app',
  //         );
  //       }
  //     case AuthError(:final message):
  //       setState(() => _passwordError = message);
  //     default:
  //       break;
  //   }
  // }
  //
  // Future<void> _continueWithFacebook() async {
  //   // Not implemented — Firebase Auth supports Facebook via
  //   // flutter_facebook_auth + FacebookAuthProvider.credential().
  // }
  //
  // Future<void> _continueWithApple() async {
  //   // Not implemented — Firebase Auth supports Apple via
  //   // sign_in_with_apple + AppleAuthProvider.credential(). Note this one
  //   // also needs the Sign In with Apple capability on the iOS target and
  //   // an Apple Developer service ID before it will work on Android.
  // }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final size = MediaQuery.of(context).size;

    return Scaffold(
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
            colors: [
              theme.colorScheme.primary.withValues(alpha: 0.08),
              theme.colorScheme.surface,
              theme.colorScheme.surface,
            ],
            stops: const [0.0, 0.35, 1.0],
          ),
        ),
        child: SafeArea(
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: size.height * 0.85),
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // The brand mark carries its own navy badge and gradient, so
                  // the container here is only the lift beneath it — tinted
                  // navy rather than the theme primary so the shadow reads as
                  // the logo's own.
                  Center(
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        boxShadow: [
                          BoxShadow(
                            color: EliteSpaceLogo.navy.withValues(alpha: 0.3),
                            blurRadius: 28,
                            offset: const Offset(0, 12),
                          ),
                        ],
                      ),
                      child: const EliteSpaceLogo(size: 84),
                    ),
                  ),
                  const SizedBox(height: 24),
                  Center(
                    child: Column(
                      children: [
                        Text(
                          'Elite Space Nepal',
                          style: theme.textTheme.headlineMedium?.copyWith(
                            fontWeight: FontWeight.w800,
                            letterSpacing: -0.6,
                          ),
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Water Billing Management System',
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: theme.textTheme.bodyMedium?.color
                                ?.withValues(alpha: 0.55),
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 36),

                  // ── Fields now sit directly on the page background ────
                  AppInput(
                    label: 'Email address',
                    floatingLabel: true,
                    controller: _emailController,
                    keyboardType: TextInputType.emailAddress,
                    textInputAction: TextInputAction.next,
                    errorText: _emailError,
                    prefixIcon: const Icon(Icons.mail_outline_rounded),
                    onChanged: (_) {
                      if (_emailError != null) {
                        setState(() => _emailError = null);
                      }
                    },
                  ),
                  const SizedBox(height: 16),
                  AppInput(
                    label: 'Password',
                    floatingLabel: true,
                    controller: _passwordController,
                    obscureText: _obscurePassword,
                    textInputAction: TextInputAction.done,
                    errorText: _passwordError,
                    prefixIcon: const Icon(Icons.lock_outline_rounded),
                    onChanged: (_) {
                      if (_passwordError != null) {
                        setState(() => _passwordError = null);
                      }
                    },
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscurePassword
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 20,
                        color: theme.colorScheme.onSurface.withValues(
                          alpha: 0.45,
                        ),
                      ),
                      onPressed: () =>
                          setState(() => _obscurePassword = !_obscurePassword),
                    ),
                  ),
                  const SizedBox(height: 14),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      GestureDetector(
                        onTap: () => setState(() => _rememberMe = !_rememberMe),
                        behavior: HitTestBehavior.opaque,
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            SizedBox(
                              width: 20,
                              height: 20,
                              child: Checkbox(
                                value: _rememberMe,
                                onChanged: (val) =>
                                    setState(() => _rememberMe = val ?? false),
                                activeColor: theme.colorScheme.primary,
                                // Material's default unselected border is
                                // heavier and darker than anything else on
                                // this page. Take the same tone as the field
                                // icons and their resting labels, at the
                                // width the fields use when focused.
                                side: BorderSide(
                                  color: theme.colorScheme.onSurface.withValues(
                                    alpha: 0.45,
                                  ),
                                  width: 1.5,
                                ),
                                visualDensity: VisualDensity.compact,
                                materialTapTargetSize:
                                    MaterialTapTargetSize.shrinkWrap,
                                shape: RoundedRectangleBorder(
                                  borderRadius: BorderRadius.circular(4),
                                ),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Text(
                              'Remember me',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.7),
                              ),
                            ),
                          ],
                        ),
                      ),
                      TextButton(
                        onPressed: () => context.push(AppRoutes.forgotPassword),
                        style: TextButton.styleFrom(
                          padding: EdgeInsets.zero,
                          minimumSize: Size.zero,
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          'Forgot password?',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.primary,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 26),
                  SizedBox(
                    width: double.infinity,
                    child: AppButton(
                      label: 'Sign in',
                      onPressed: _isLoading ? null : _login,
                      isLoading: _isLoading,
                    ),
                  ),

                  const SizedBox(height: 28),

                  // ── Divider ────────────────────────────────────────
                  Row(
                    children: [
                      Expanded(
                        child: Divider(
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.15,
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(horizontal: 12),
                        child: Text(
                          'Or continue with',
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: theme.colorScheme.onSurface.withValues(
                              alpha: 0.5,
                            ),
                          ),
                        ),
                      ),
                      Expanded(
                        child: Divider(
                          color: theme.colorScheme.outline.withValues(
                            alpha: 0.15,
                          ),
                        ),
                      ),
                    ],
                  ),

                  const SizedBox(height: 18),

                  // ── Social sign-in ──────────────────────────────────
                  // Inert by design. The REST API issues JWTs for
                  // email/password only, so there is nothing behind these
                  // yet — but they are drawn at full strength rather than
                  // greyed out. Swap the empty callbacks for the handlers
                  // kept above once Firebase Auth is restored.
                  //
                  // Stacked rather than sat side by side: three providers
                  // split across one row leaves each too narrow for a
                  // "Continue with …" label, and full-width rows give the
                  // provider names room while keeping every target the same
                  // size as the Sign in button above.
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      _SocialButton(
                        theme: theme,
                        label: 'Continue with Google',
                        icon: const _GoogleLogo(size: 18),
                        onPressed: () {},
                      ),
                      const SizedBox(height: 12),
                      _SocialButton(
                        theme: theme,
                        label: 'Continue with Facebook',
                        icon: const Icon(
                          Icons.facebook_rounded,
                          size: 20,
                          color: Color(0xFF1877F2),
                        ),
                        onPressed: () {},
                      ),
                      const SizedBox(height: 12),
                      // The Apple mark has to invert with the theme — black on
                      // light, white on dark — so it takes onSurface rather
                      // than a fixed brand color like the two above.
                      _SocialButton(
                        theme: theme,
                        label: 'Continue with Apple',
                        icon: Icon(
                          Icons.apple,
                          size: 22,
                          color: theme.colorScheme.onSurface,
                        ),
                        onPressed: () {},
                      ),
                    ],
                  ),

                  const SizedBox(height: 24),

                  // Sign-up link removed: accounts are provisioned by an
                  // admin via KhaneyPaniStaff/AddStaff, not self-service.
                  // The SignUpScreen and its /sign-up route are still
                  // registered — only this entry point is gone.
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

// ── Social sign-in button ─────────────────────────────────────────────────────

class _SocialButton extends StatelessWidget {
  const _SocialButton({
    required this.theme,
    required this.label,
    required this.icon,
    required this.onPressed,
  });

  final ThemeData theme;
  final String label;
  final Widget icon;

  /// Always non-null, so the button always renders at full strength. The
  /// greyed-out variant this used to have is gone: nothing passes null any
  /// more, and keeping the branch meant carrying a styling path no screen
  /// could reach.
  final VoidCallback onPressed;

  @override
  Widget build(BuildContext context) {
    return OutlinedButton(
      onPressed: onPressed,
      style: OutlinedButton.styleFrom(
        padding: const EdgeInsets.symmetric(vertical: 13),
        side: BorderSide(
          color: theme.colorScheme.outline.withValues(alpha: 0.18),
        ),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        backgroundColor: theme.colorScheme.surfaceContainerLow,
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          icon,
          const SizedBox(width: 8),
          Text(
            label,
            style: theme.textTheme.bodyMedium?.copyWith(
              fontWeight: FontWeight.w600,
              color: theme.colorScheme.onSurface.withValues(alpha: 0.8),
            ),
          ),
        ],
      ),
    );
  }
}

// ── Google "G" mark ───────────────────────────────────────────────────────────
// Approximated with colored arcs since Material Icons has no official Google
// glyph. Swap for the real brand SVG asset if pixel-perfect branding matters.

class _GoogleLogo extends StatelessWidget {
  const _GoogleLogo({required this.size});
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _GoogleLogoPainter()),
    );
  }
}

class _GoogleLogoPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final center = Offset(size.width / 2, size.height / 2);
    final radius = size.width / 2;
    final strokeWidth = size.width * 0.22;
    final rect = Rect.fromCircle(
      center: center,
      radius: radius - strokeWidth / 2,
    );

    Paint paintFor(Color color) => Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.butt;

    // Four arcs approximating Google's four-color ring, plus the blue bar.
    canvas.drawArc(rect, -0.35, 1.7, false, paintFor(const Color(0xFF4285F4)));
    canvas.drawArc(rect, 1.35, 1.3, false, paintFor(const Color(0xFF34A853)));
    canvas.drawArc(rect, 2.65, 1.3, false, paintFor(const Color(0xFFFBBC05)));
    canvas.drawArc(rect, 3.95, 1.6, false, paintFor(const Color(0xFFEA4335)));

    // Blue horizontal bar (the "G" crossbar).
    final barPaint = Paint()..color = const Color(0xFF4285F4);
    canvas.drawRect(
      Rect.fromLTWH(
        center.dx,
        center.dy - strokeWidth / 2,
        radius - strokeWidth * 0.3,
        strokeWidth,
      ),
      barPaint,
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
