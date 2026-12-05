import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../../core/constants/app_fonts.dart';
import '../../../core/constants/app_spacing.dart';
import '../../../core/di/service_locator.dart';
import '../../../core/layout/role_navigation.dart';
import '../../../core/theme/app_motion.dart';
import '../../../data/repositories/mock_data.dart';
import '../../../data/services/auth_rules.dart';
import '../../../routes/routes.dart';
import '../../../shared/widgets/qb_logo.dart';
import '../viewmodels/forgot_password_viewmodel.dart';
import '../viewmodels/login_viewmodel.dart';
import 'auth_demo_accounts.dart';

// ---------------------------------------------------------------------------
// Palette & typography tokens matching LandingPage (Ikebana Ma Alcove)
// ---------------------------------------------------------------------------

abstract final class _ModalAlcove {
  static const plaster = Color(0xFFF3EFEA);
  static const plasterDeep = Color(0xFFE9E3DA);
  static const vellumField = Color(0xFFFAF8F5);
  static const ink = Color(0xFF2B2723);
  static const inkMuted = Color(0xFF6B635B);
  static const iris = Color(0xFF254E9B);
  static const irisHover = Color(0xFF1D3F7E);
  static const bronze = Color(0xFF6E563F);
  static const bronzeRule = Color(0xFFD5CCC0);
  static const error = Color(0xFFB4342A);
  static const errorBg = Color(0xFFF7EAE8);
  static const success = Color(0xFF1E5E3A);
  static const successBg = Color(0xFFE8F1EC);

  static const _fallback = AppFonts.fallback;

  static TextStyle display(
    double size, {
    FontWeight weight = FontWeight.w700,
    Color color = ink,
    double height = 1.04,
    double letterSpacing = -0.4,
  }) => TextStyle(
    fontFamily: 'BarlowCondensed',
    fontFamilyFallback: _fallback,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  static TextStyle body(
    double size, {
    FontWeight weight = FontWeight.w400,
    Color color = ink,
    double height = 1.45,
    double letterSpacing = 0,
  }) => TextStyle(
    fontFamily: 'Barlow',
    fontFamilyFallback: _fallback,
    fontSize: size,
    fontWeight: weight,
    color: color,
    height: height,
    letterSpacing: letterSpacing,
  );

  static ThemeData theme(BuildContext context) {
    final base = Theme.of(context);
    const borderEnabled = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: bronzeRule, width: 1),
    );
    const borderFocused = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: iris, width: 1.8),
    );
    const borderError = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: error, width: 1.4),
    );
    const borderFocusedError = OutlineInputBorder(
      borderRadius: BorderRadius.zero,
      borderSide: BorderSide(color: error, width: 1.8),
    );

    return base.copyWith(
      scaffoldBackgroundColor: plaster,
      canvasColor: vellumField,
      colorScheme: base.colorScheme.copyWith(
        primary: iris,
        onPrimary: Colors.white,
        surface: plaster,
        onSurface: ink,
        error: error,
      ),
      textSelectionTheme: TextSelectionThemeData(
        cursorColor: iris,
        selectionColor: iris.withValues(alpha: 0.18),
        selectionHandleColor: iris,
      ),
      textTheme: base.textTheme.copyWith(
        bodyLarge: body(15.5, weight: FontWeight.w500),
        bodyMedium: body(14.5),
        bodySmall: body(12.5, color: inkMuted),
        titleMedium: body(15.5, weight: FontWeight.w500),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: vellumField,
        isDense: false,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 14,
          vertical: 14,
        ),
        labelStyle: body(14.5, color: inkMuted),
        floatingLabelStyle: body(13.5, weight: FontWeight.w600, color: iris),
        hintStyle: body(14.5, color: inkMuted),
        helperStyle: body(12.5, color: inkMuted),
        errorStyle: body(12.5, weight: FontWeight.w500, color: error),
        prefixIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.error)) return error;
          if (states.contains(WidgetState.focused)) return iris;
          return bronze;
        }),
        suffixIconColor: WidgetStateColor.resolveWith((states) {
          if (states.contains(WidgetState.focused)) return iris;
          return inkMuted;
        }),
        border: borderEnabled,
        enabledBorder: borderEnabled,
        focusedBorder: borderFocused,
        errorBorder: borderError,
        focusedErrorBorder: borderFocusedError,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.fromHeight(48)),
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          elevation: const WidgetStatePropertyAll(0),
          backgroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return iris.withValues(alpha: 0.45);
            }
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.pressed)) {
              return irisHover;
            }
            return iris;
          }),
          foregroundColor: const WidgetStatePropertyAll(Colors.white),
          textStyle: WidgetStatePropertyAll(
            body(15, weight: FontWeight.w600, letterSpacing: 0.4),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: ButtonStyle(
          shape: const WidgetStatePropertyAll(
            RoundedRectangleBorder(borderRadius: BorderRadius.zero),
          ),
          foregroundColor: WidgetStateProperty.resolveWith((states) {
            if (states.contains(WidgetState.disabled)) {
              return inkMuted.withValues(alpha: 0.5);
            }
            if (states.contains(WidgetState.hovered) ||
                states.contains(WidgetState.focused)) {
              return iris;
            }
            return bronze;
          }),
          overlayColor: WidgetStatePropertyAll(iris.withValues(alpha: 0.08)),
          textStyle: WidgetStatePropertyAll(
            body(14, weight: FontWeight.w600, letterSpacing: 0.1),
          ),
          padding: const WidgetStatePropertyAll(
            EdgeInsets.symmetric(horizontal: 10, vertical: 8),
          ),
        ),
      ),
    );
  }
}

/// Opens the sign-in modal over the current (public) page.
Future<void> showLoginDialog(BuildContext context) {
  return showGeneralDialog<void>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Close sign in',
    barrierColor: const Color(0xFF1E1B18).withValues(alpha: 0.62),
    transitionDuration: AppMotion.medium,
    pageBuilder: (_, _, _) => const LoginDialog(),
    transitionBuilder: (context, animation, _, child) =>
        AppMotion.dialog(animation, child),
  );
}

/// Sign-in form, with a "forgot password" step, shown as a modal.
class LoginDialog extends StatefulWidget {
  const LoginDialog({super.key, this.usesApi, this.showDemoLogins});

  /// Overrides the build-time [useApi] flag in tests.
  final bool? usesApi;

  /// Overrides whether the demo account dropdown shows (tests).
  final bool? showDemoLogins;

  @override
  State<LoginDialog> createState() => _LoginDialogState();
}

class _LoginDialogState extends State<LoginDialog> {
  final _loginKey = GlobalKey<FormState>();
  final _resetKey = GlobalKey<FormState>();
  final _resetConfirmKey = GlobalKey<FormState>();
  final _firstPasswordKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _resetEmail = TextEditingController();
  final _resetCode = TextEditingController();
  final _resetNewPassword = TextEditingController();
  final _resetConfirmPassword = TextEditingController();
  final _newPassword = TextEditingController();
  final _confirmPassword = TextEditingController();
  bool _obscure = true;
  bool _obscureNew = true;
  bool _obscureReset = true;
  bool _forgot = false;
  bool _mustSetPassword = false;
  String? _signInNotice;

  late final _login = LoginViewModel(
    auth: getIt(),
    users: getIt(),
    session: getIt(),
    usesApi: widget.usesApi,
    showDemoLogins: widget.showDemoLogins,
  )..loadDemoAccounts();
  late final _reset = ForgotPasswordViewModel(auth: getIt());

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    _resetEmail.dispose();
    _resetCode.dispose();
    _resetNewPassword.dispose();
    _resetConfirmPassword.dispose();
    _newPassword.dispose();
    _confirmPassword.dispose();
    _login.dispose();
    _reset.dispose();
    super.dispose();
  }

  Future<void> _signIn() async {
    if (!_loginKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final router = GoRouter.of(context);
    final ok = await _login.signIn(_email.text, _password.text);
    if (!ok) return;
    if (_login.mustChangePassword) {
      setState(() {
        _mustSetPassword = true;
        _forgot = false;
      });
      return;
    }
    final target = _login.hasSeveralRoles
        ? AppRoutes.chooseRole
        : RoleNavigation.homeFor(_login.activeRole);
    if (navigator.canPop()) navigator.pop();
    router.go(target);
  }

  Future<void> _saveFirstPassword() async {
    if (!_firstPasswordKey.currentState!.validate()) return;
    final navigator = Navigator.of(context);
    final router = GoRouter.of(context);
    final ok = await _login.completeFirstLoginPasswordChange(
      _password.text,
      _newPassword.text,
    );
    if (!ok) return;
    final target = _login.hasSeveralRoles
        ? AppRoutes.chooseRole
        : RoleNavigation.homeFor(_login.activeRole);
    if (navigator.canPop()) navigator.pop();
    router.go(target);
  }

  void _closeDialog() {
    if (_mustSetPassword) {
      _login.cancelFirstLogin();
    }
    Navigator.of(context).pop();
  }

  Future<void> _sendReset() async {
    if (!_resetKey.currentState!.validate()) return;
    await _reset.requestReset(_resetEmail.text);
  }

  Future<void> _confirmReset() async {
    if (!_resetConfirmKey.currentState!.validate()) return;
    final sentEmail = _reset.sentTo ?? _resetEmail.text.trim();
    final ok = await _reset.confirmReset(
      code: _resetCode.text,
      newPassword: _resetNewPassword.text,
    );
    if (!ok || !mounted) return;
    _email.text = sentEmail;
    _password.clear();
    _resetCode.clear();
    _resetNewPassword.clear();
    _resetConfirmPassword.clear();
    _reset.clear();
    setState(() {
      _forgot = false;
      _signInNotice = 'Password updated. Sign in with your new password.';
    });
  }

  void _showForgot(bool value) {
    if (value) {
      if (_resetEmail.text.isEmpty) _resetEmail.text = _email.text;
    } else {
      _reset.clear();
      _resetCode.clear();
      _resetNewPassword.clear();
      _resetConfirmPassword.clear();
    }
    setState(() {
      _forgot = value;
      if (value) _signInNotice = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    final phone = MediaQuery.sizeOf(context).width < 480;
    return Theme(
      data: _ModalAlcove.theme(context),
      child: Dialog(
        backgroundColor: _ModalAlcove.plaster,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        insetPadding: EdgeInsets.symmetric(
          horizontal: phone ? AppSpacing.lg : AppSpacing.xl,
          vertical: AppSpacing.xl,
        ),
        shape: const RoundedRectangleBorder(
          borderRadius: BorderRadius.zero,
          side: BorderSide(color: _ModalAlcove.bronze, width: 1.5),
        ),
        clipBehavior: Clip.antiAlias,
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _ModalAlcove.plaster,
            boxShadow: [
              BoxShadow(
                color: _ModalAlcove.ink.withValues(alpha: 0.24),
                blurRadius: 28,
                offset: const Offset(0, 14),
              ),
            ],
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 448),
            child: ListenableBuilder(
              listenable: Listenable.merge([_login, _reset]),
              builder: (context, _) => Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _Header(onClose: _closeDialog),
                  Flexible(
                    child: CustomPaint(
                      painter: const _ModalGridPainter(),
                      child: SingleChildScrollView(
                        padding: EdgeInsets.fromLTRB(
                          phone ? AppSpacing.xl : AppSpacing.xxl,
                          AppSpacing.xl,
                          phone ? AppSpacing.xl : AppSpacing.xxl,
                          AppSpacing.xl,
                        ),
                        // The card resizes smoothly as it swaps between sign-in
                        // and password reset.
                        child: AnimatedSize(
                          duration: AppMotion.medium,
                          curve: AppMotion.enter,
                          alignment: Alignment.topCenter,
                          child: AnimatedSwitcher(
                            duration: AppMotion.medium,
                            switchInCurve: AppMotion.switchIn,
                            switchOutCurve: AppMotion.switchOut,
                            layoutBuilder: (current, previous) => Stack(
                              alignment: Alignment.topCenter,
                              children: [...previous, ?current],
                            ),
                            transitionBuilder: (child, animation) =>
                                FadeTransition(
                                  opacity: animation,
                                  child: SlideTransition(
                                    position: Tween(
                                      begin: const Offset(0.03, 0),
                                      end: Offset.zero,
                                    ).animate(animation),
                                    child: child,
                                  ),
                                ),
                            child: _mustSetPassword
                                ? _buildFirstLoginPassword(context)
                                : _forgot
                                ? _buildReset(context)
                                : _buildLogin(context),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildFirstLoginPassword(BuildContext context) {
    return Column(
      key: const ValueKey('first-login-password'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Set your new password',
          style: _ModalAlcove.display(34, weight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Since this is your first time signing in with a temporary password, please choose a new password to continue.',
          style: _ModalAlcove.body(14.5, color: _ModalAlcove.inkMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        Form(
          key: _firstPasswordKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _newPassword,
                autofocus: true,
                obscureText: _obscureNew,
                style: _ModalAlcove.body(15, weight: FontWeight.w500),
                decoration: InputDecoration(
                  labelText: 'New password',
                  helperText: 'At least 8 characters with a letter and a digit',
                  prefixIcon: const Icon(Icons.lock_outline_rounded, size: 20),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscureNew
                          ? Icons.visibility_outlined
                          : Icons.visibility_off_outlined,
                      size: 20,
                    ),
                    onPressed: () => setState(() => _obscureNew = !_obscureNew),
                  ),
                ),
                validator: AuthRules.validateNewPassword,
              ),
              const SizedBox(height: AppSpacing.md),
              TextFormField(
                controller: _confirmPassword,
                obscureText: _obscureNew,
                style: _ModalAlcove.body(15, weight: FontWeight.w500),
                decoration: const InputDecoration(
                  labelText: 'Confirm new password',
                  prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
                ),
                validator: (v) {
                  if (v == null || v.isEmpty) {
                    return 'Confirm your new password.';
                  }
                  if (v != _newPassword.text) {
                    return 'Passwords do not match.';
                  }
                  return null;
                },
                onFieldSubmitted: (_) => _saveFirstPassword(),
              ),
              if (_login.error != null) ...[
                const SizedBox(height: AppSpacing.md),
                _ErrorBanner(message: _login.error!),
              ],
              const SizedBox(height: AppSpacing.xl),
              FilledButton(
                onPressed: _login.isBusy ? null : _saveFirstPassword,
                child: _login.isBusy
                    ? const _BusySpinner()
                    : const Text('Confirm & continue'),
              ),
              const SizedBox(height: AppSpacing.sm),
              TextButton(
                onPressed: _login.isBusy ? null : _closeDialog,
                child: const Text('Cancel'),
              ),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildLogin(BuildContext context) {
    return Column(
      key: const ValueKey('login'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Welcome back',
          style: _ModalAlcove.display(34, weight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          'Sign in with your company account.',
          style: _ModalAlcove.body(15, color: _ModalAlcove.inkMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        AutofillGroup(
          child: Form(
            key: _loginKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                if (_login.demoAccounts.isNotEmpty) ...[
                  AuthDemoAccounts(
                    accounts: _login.demoAccounts,
                    onSelected: (a) {
                      _email.text = a.user.email;
                      _password.text = MockData.demoPassword;
                    },
                  ),
                  const SizedBox(height: AppSpacing.lg),
                ],
                TextFormField(
                  controller: _email,
                  autofocus: true,
                  style: _ModalAlcove.body(15, weight: FontWeight.w500),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  textInputAction: TextInputAction.next,
                  validator: AuthRules.validateEmail,
                ),
                const SizedBox(height: AppSpacing.lg),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  style: _ModalAlcove.body(15, weight: FontWeight.w500),
                  autofillHints: const [AutofillHints.password],
                  decoration: InputDecoration(
                    labelText: 'Password',
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      tooltip: _obscure ? 'Show password' : 'Hide password',
                      icon: Icon(
                        _obscure
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () => setState(() => _obscure = !_obscure),
                    ),
                  ),
                  onFieldSubmitted: (_) => _signIn(),
                  validator: AuthRules.validatePasswordPresent,
                ),
                const SizedBox(height: 4),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => _showForgot(true),
                    child: const Text('Forgot password?'),
                  ),
                ),
                const SizedBox(height: 4),
                if (_signInNotice != null) ...[
                  _SuccessBanner(message: _signInNotice!),
                  const SizedBox(height: AppSpacing.md),
                ],
                if (_login.error != null) ...[
                  _ErrorBanner(message: _login.error!),
                  const SizedBox(height: AppSpacing.md),
                ],
                FilledButton(
                  onPressed: _login.isBusy ? null : _signIn,
                  child: _login.isBusy
                      ? const _BusySpinner()
                      : const Text('Sign in'),
                ),
              ],
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildReset(BuildContext context) {
    final sentTo = _reset.sentTo;
    return Column(
      key: const ValueKey('reset'),
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Reset your password',
          style: _ModalAlcove.display(34, weight: FontWeight.w700),
        ),
        const SizedBox(height: 6),
        Text(
          sentTo == null
              ? 'Enter your account email to request a 6-digit reset code.'
              : 'If $sentTo belongs to an account, a 6-digit reset code has '
                    'been generated. Check your email or ask your system '
                    'administrator for the code, then enter it below.',
          style: _ModalAlcove.body(14.5, color: _ModalAlcove.inkMuted),
        ),
        const SizedBox(height: AppSpacing.xl),
        if (sentTo == null)
          Form(
            key: _resetKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _resetEmail,
                  autofocus: true,
                  style: _ModalAlcove.body(15, weight: FontWeight.w500),
                  decoration: const InputDecoration(
                    labelText: 'Email',
                    prefixIcon: Icon(Icons.mail_outline_rounded, size: 20),
                  ),
                  keyboardType: TextInputType.emailAddress,
                  onFieldSubmitted: (_) => _sendReset(),
                  validator: AuthRules.validateEmail,
                ),
                if (_reset.error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ErrorBanner(message: _reset.error!),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: _reset.isBusy ? null : _sendReset,
                  child: _reset.isBusy
                      ? const _BusySpinner()
                      : const Text('Send reset code'),
                ),
              ],
            ),
          )
        else
          Form(
            key: _resetConfirmKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                TextFormField(
                  controller: _resetCode,
                  autofocus: true,
                  style: _ModalAlcove.body(15, weight: FontWeight.w500),
                  decoration: const InputDecoration(
                    labelText: '6-digit reset code',
                    prefixIcon: Icon(Icons.pin_outlined, size: 20),
                  ),
                  keyboardType: TextInputType.number,
                  textInputAction: TextInputAction.next,
                  validator: (v) {
                    final s = v?.trim() ?? '';
                    if (s.length != 6 || int.tryParse(s) == null) {
                      return 'Enter the 6-digit code from your email.';
                    }
                    return null;
                  },
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _resetNewPassword,
                  obscureText: _obscureReset,
                  style: _ModalAlcove.body(15, weight: FontWeight.w500),
                  decoration: InputDecoration(
                    labelText: 'New password',
                    helperText:
                        'At least 8 characters with a letter and a digit',
                    prefixIcon: const Icon(
                      Icons.lock_outline_rounded,
                      size: 20,
                    ),
                    suffixIcon: IconButton(
                      icon: Icon(
                        _obscureReset
                            ? Icons.visibility_outlined
                            : Icons.visibility_off_outlined,
                        size: 20,
                      ),
                      onPressed: () =>
                          setState(() => _obscureReset = !_obscureReset),
                    ),
                  ),
                  textInputAction: TextInputAction.next,
                  validator: AuthRules.validateNewPassword,
                ),
                const SizedBox(height: AppSpacing.md),
                TextFormField(
                  controller: _resetConfirmPassword,
                  obscureText: _obscureReset,
                  style: _ModalAlcove.body(15, weight: FontWeight.w500),
                  decoration: const InputDecoration(
                    labelText: 'Confirm new password',
                    prefixIcon: Icon(Icons.lock_outline_rounded, size: 20),
                  ),
                  validator: (v) {
                    if (v == null || v.isEmpty) {
                      return 'Confirm your new password.';
                    }
                    if (v != _resetNewPassword.text) {
                      return 'Passwords do not match.';
                    }
                    return null;
                  },
                  onFieldSubmitted: (_) => _confirmReset(),
                ),
                if (_reset.error != null) ...[
                  const SizedBox(height: AppSpacing.md),
                  _ErrorBanner(message: _reset.error!),
                ],
                const SizedBox(height: AppSpacing.lg),
                FilledButton(
                  onPressed: _reset.isBusy ? null : _confirmReset,
                  child: _reset.isBusy
                      ? const _BusySpinner()
                      : const Text('Reset password'),
                ),
                const SizedBox(height: AppSpacing.xs),
                TextButton(
                  onPressed: _reset.isBusy
                      ? null
                      : () => _reset.requestReset(sentTo),
                  child: const Text('Resend code'),
                ),
              ],
            ),
          ),
        const SizedBox(height: AppSpacing.sm),
        TextButton.icon(
          onPressed: () => _showForgot(false),
          icon: const Icon(Icons.arrow_back_rounded, size: 17),
          label: const Text('Back to sign in'),
        ),
      ],
    );
  }
}

class _BusySpinner extends StatelessWidget {
  const _BusySpinner();

  @override
  Widget build(BuildContext context) {
    return const SizedBox.square(
      dimension: 18,
      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
    );
  }
}

class _Header extends StatelessWidget {
  const _Header({required this.onClose});
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(AppSpacing.xl, 14, AppSpacing.sm, 14),
      decoration: const BoxDecoration(
        color: _ModalAlcove.plasterDeep,
        border: Border(
          bottom: BorderSide(color: _ModalAlcove.bronze, width: 2),
        ),
      ),
      child: Row(
        children: [
          Image.asset(
            QbLogo.asset,
            height: 30,
            filterQuality: FilterQuality.medium,
            semanticLabel: 'Queen Builders logo',
          ),
          const SizedBox(width: 10),
          Expanded(
            child: FittedBox(
              fit: BoxFit.scaleDown,
              alignment: Alignment.centerLeft,
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    'QUEEN BUILDERS',
                    style: _ModalAlcove.display(
                      18,
                      weight: FontWeight.w700,
                      letterSpacing: 1.0,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Container(
                    width: 1,
                    height: 13,
                    color: _ModalAlcove.bronzeRule,
                  ),
                  const SizedBox(width: 10),
                  Text(
                    'CPMS',
                    style: _ModalAlcove.body(
                      11.5,
                      weight: FontWeight.w600,
                      color: _ModalAlcove.bronze,
                      letterSpacing: 1.2,
                    ),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 8),
          IconButton(
            tooltip: 'Close',
            style: IconButton.styleFrom(
              shape: const RoundedRectangleBorder(
                borderRadius: BorderRadius.zero,
              ),
            ),
            onPressed: onClose,
            icon: const Icon(
              Icons.close_rounded,
              size: 20,
              color: _ModalAlcove.ink,
            ),
          ),
        ],
      ),
    );
  }
}

class _ModalGridPainter extends CustomPainter {
  const _ModalGridPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final gridPaint = Paint()
      ..color = _ModalAlcove.bronze.withValues(alpha: 0.045)
      ..strokeWidth = 1.0;

    final cornerPaint = Paint()
      ..color = _ModalAlcove.bronze.withValues(alpha: 0.28)
      ..strokeWidth = 1.2;

    const step = 48.0;
    for (var x = step; x < size.width; x += step) {
      canvas.drawLine(Offset(x, 0), Offset(x, size.height), gridPaint);
    }
    for (var y = step; y < size.height; y += step) {
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle architectural corner registration brackets at bottom corners
    if (size.width > 64 && size.height > 64) {
      const inset = 10.0;
      const arm = 12.0;
      final b = size.height - inset;
      final r = size.width - inset;
      canvas.drawLine(Offset(inset, b), Offset(inset + arm, b), cornerPaint);
      canvas.drawLine(Offset(inset, b), Offset(inset, b - arm), cornerPaint);
      canvas.drawLine(Offset(r, b), Offset(r - arm, b), cornerPaint);
      canvas.drawLine(Offset(r, b), Offset(r, b - arm), cornerPaint);
    }
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}

class _SuccessBanner extends StatelessWidget {
  const _SuccessBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: _ModalAlcove.successBg,
        border: Border.all(color: _ModalAlcove.success.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.check_circle_outline_rounded,
            size: 18,
            color: _ModalAlcove.success,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: _ModalAlcove.body(
                13.5,
                weight: FontWeight.w500,
                color: _ModalAlcove.success,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});
  final String message;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: AppSpacing.md,
        vertical: AppSpacing.sm + 2,
      ),
      decoration: BoxDecoration(
        color: _ModalAlcove.errorBg,
        border: Border.all(color: _ModalAlcove.error.withValues(alpha: 0.45)),
      ),
      child: Row(
        children: [
          const Icon(
            Icons.error_outline_rounded,
            size: 18,
            color: _ModalAlcove.error,
          ),
          const SizedBox(width: AppSpacing.sm),
          Expanded(
            child: Text(
              message,
              style: _ModalAlcove.body(
                13.5,
                weight: FontWeight.w500,
                color: _ModalAlcove.error,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
