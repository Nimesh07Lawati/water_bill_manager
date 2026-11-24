import 'package:water_bill_manager/app/app_core/utility/app_validators.dart';
import 'package:water_bill_manager/app/app_core/extension/core_route_extension.dart';
import 'package:water_bill_manager/app/app_core/widgets/elite_space_logo.dart';

/// Password recovery, reached from the "Forgot password?" link on login.
///
/// Dressed as a sibling of the login and sign-up screens — same gradient, same
/// brand mark, no header — because it is part of the same unauthenticated
/// flow and a form-style app bar would read as a page from inside the app.
///
/// The email is validated for real; that part needs no server. What it will
/// not do is claim the mail went out. `Authentication/login` is the only auth
/// endpoint the REST API exposes today, so there is nothing to post a reset
/// request to, and a screen that said "check your inbox" would leave someone
/// waiting on an email that is never coming. Until the endpoint lands, a valid
/// address gets an honest answer and a pointer to the administrator who can
/// actually reset it — mirroring how [AdminChangePasswordPage] handles the
/// same gap.
///
/// When the endpoint does arrive, `_submit` is the only part that changes:
/// swap the notice for the call, then show the sent-state copy.
class ForgotPasswordScreen extends ConsumerStatefulWidget {
  const ForgotPasswordScreen({super.key});

  @override
  ConsumerState<ForgotPasswordScreen> createState() =>
      _ForgotPasswordScreenState();
}

class _ForgotPasswordScreenState extends ConsumerState<ForgotPasswordScreen> {
  final _emailController = TextEditingController();

  String? _emailError;

  @override
  void dispose() {
    _emailController.dispose();
    super.dispose();
  }

  bool _validate() {
    final emailErr = AppValidators.validateEmail(_emailController.text);
    setState(() => _emailError = emailErr);
    return emailErr == null;
  }

  void _submit() {
    if (!_validate()) return;

    SnackbarService.showTop(
      context,
      'Password resets are not available yet. Ask an administrator to '
      'reset your password.',
      icon: Icons.cloud_off_rounded,
      backgroundColor: const Color(0xFFDD7B14),
    );
  }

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
          child: Stack(
            children: [
              // Back arrow floats over the gradient rather than sitting in an
              // app bar, so the brand mark stays the first thing read.
              Align(
                alignment: Alignment.topLeft,
                child: Padding(
                  padding: const EdgeInsets.only(left: 8, top: 4),
                  child: IconButton(
                    icon: const Icon(Icons.arrow_back_rounded),
                    color: theme.colorScheme.onSurface,
                    onPressed: () => context.pop(),
                  ),
                ),
              ),
              SingleChildScrollView(
                padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
                child: ConstrainedBox(
                  constraints: BoxConstraints(minHeight: size.height * 0.85),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    crossAxisAlignment: CrossAxisAlignment.center,
                    children: [
                      Center(
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            shape: BoxShape.circle,
                            boxShadow: [
                              BoxShadow(
                                color: EliteSpaceLogo.navy.withValues(
                                  alpha: 0.3,
                                ),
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
                              'Forgot password?',
                              style: theme.textTheme.headlineMedium?.copyWith(
                                fontWeight: FontWeight.w800,
                                letterSpacing: -0.6,
                              ),
                              textAlign: TextAlign.center,
                            ),
                            const SizedBox(height: 8),
                            Padding(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 8,
                              ),
                              child: Text(
                                'Enter the email address on your account and '
                                'we will send you a link to reset your '
                                'password.',
                                style: theme.textTheme.bodyMedium?.copyWith(
                                  color: theme.textTheme.bodyMedium?.color
                                      ?.withValues(alpha: 0.55),
                                  height: 1.45,
                                ),
                                textAlign: TextAlign.center,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(height: 36),

                      AppInput(
                        label: 'Email address',
                        floatingLabel: true,
                        controller: _emailController,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.done,
                        errorText: _emailError,
                        prefixIcon: const Icon(Icons.mail_outline_rounded),
                        onChanged: (_) {
                          if (_emailError != null) {
                            setState(() => _emailError = null);
                          }
                        },
                        onEditingComplete: _submit,
                      ),
                      const SizedBox(height: 26),

                      SizedBox(
                        width: double.infinity,
                        child: AppButton(
                          label: 'Send reset link',
                          onPressed: _submit,
                        ),
                      ),

                      const SizedBox(height: 20),
                      Center(
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Text(
                              'Remembered it? ',
                              style: theme.textTheme.bodySmall?.copyWith(
                                color: theme.textTheme.bodySmall?.color
                                    ?.withValues(alpha: 0.6),
                              ),
                            ),
                            GestureDetector(
                              onTap: () => context.pop(),
                              child: Text(
                                'Sign in',
                                style: theme.textTheme.bodySmall?.copyWith(
                                  color: theme.colorScheme.primary,
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
