import 'package:material_ui/material_ui.dart';

import '../../core/constants/app_constants.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/form_validators.dart';
import '../controllers/oppor_controller.dart';
import 'splash_screen.dart';

enum AuthMode { login, signUp }

/// Modern, responsive authentication screen offering both **Sign In** and
/// **Create Account** forms with real-time validation, password strength
/// feedback, and offline guest access.
class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
    this.initialMode = AuthMode.login,
  });

  final OpporController controller;
  final AuthMode initialMode;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  late AuthMode _mode;

  @override
  void initState() {
    super.initState();
    _mode = widget.initialMode;
  }

  void _switchMode(AuthMode mode) {
    if (_mode == mode) return;
    setState(() => _mode = mode);
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final isDark = Theme.of(context).brightness == Brightness.dark;

    return Scaffold(
      body: LayoutBuilder(
        builder: (context, constraints) {
          final isWide = constraints.maxWidth >= 900;

          final formPanel = _AuthFormPanel(
            mode: _mode,
            controller: widget.controller,
            onModeChanged: _switchMode,
            showCompactHeader: !isWide,
          );

          if (isWide) {
            return Row(
              children: [
                Expanded(
                  flex: 5,
                  child: _AuthBrandShowcase(isDark: isDark),
                ),
                Expanded(
                  flex: 6,
                  child: Container(
                    color: context.colors.surface,
                    child: SafeArea(
                      child: Center(
                        child: SingleChildScrollView(
                          padding: const EdgeInsets.all(AppConstants.space2xl),
                          child: ConstrainedBox(
                            constraints: const BoxConstraints(maxWidth: 460),
                            child: formPanel,
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            );
          }

          return Container(
            decoration: BoxDecoration(
              gradient: LinearGradient(
                colors: <Color>[
                  oppor.wordContainer.withValues(alpha: isDark ? 0.35 : 0.65),
                  context.colors.surface,
                  context.colors.surface,
                ],
                stops: const <double>[0.0, 0.36, 1.0],
                begin: Alignment.topCenter,
                end: Alignment.bottomCenter,
              ),
            ),
            child: SafeArea(
              child: Center(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.fromLTRB(
                    AppConstants.spaceLg,
                    AppConstants.spaceMd,
                    AppConstants.spaceLg,
                    AppConstants.space2xl,
                  ),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(maxWidth: 460),
                    child: formPanel,
                  ),
                ),
              ),
            ),
          );
        },
      ),
    );
  }
}

class _AuthBrandShowcase extends StatelessWidget {
  const _AuthBrandShowcase({required this.isDark});

  final bool isDark;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Container(
      height: double.infinity,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: <Color>[
            isDark ? const Color(0xFF141C4F) : const Color(0xFF2334A4),
            oppor.heroStart,
            oppor.heroEnd,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      child: Stack(
        children: [
          Positioned(
            top: -80,
            right: -60,
            child: Container(
              width: 260,
              height: 260,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFFFF8A6B).withValues(alpha: 0.25),
                    const Color(0xFFFF8A6B).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          Positioned(
            bottom: -90,
            left: -70,
            child: Container(
              width: 280,
              height: 280,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                gradient: RadialGradient(
                  colors: <Color>[
                    const Color(0xFF5ED4AD).withValues(alpha: 0.22),
                    const Color(0xFF5ED4AD).withValues(alpha: 0.0),
                  ],
                ),
              ),
            ),
          ),
          SafeArea(
            child: Padding(
              padding: const EdgeInsets.all(48),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      const OpporaLogoMark(size: 52),
                      const SizedBox(width: AppConstants.spaceSm),
                      Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            AppConstants.appName,
                            style: context.textTheme.headlineSmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w900,
                              letterSpacing: 3,
                            ),
                          ),
                          Text(
                            AppConstants.domainName,
                            style: context.textTheme.labelMedium?.copyWith(
                              color: Colors.white70,
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                  const Spacer(),
                  Text(
                    'Build lasting vocabulary through contrast.',
                    style: context.textTheme.displaySmall?.copyWith(
                      color: Colors.white,
                      fontWeight: FontWeight.w900,
                      height: 1.14,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceMd),
                  Text(
                    'Study 60+ curated English opposite word pairs with real sentences, flip 3D flashcards, and track your mastery offline.',
                    style: context.textTheme.bodyLarge?.copyWith(
                      color: Colors.white.withValues(alpha: 0.85),
                      height: 1.5,
                    ),
                  ),
                  const SizedBox(height: AppConstants.spaceXl),
                  const _BrandFeatureLine(
                    icon: Icons.menu_book_rounded,
                    text: 'Clear meanings, phonetics & usage tips',
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  const _BrandFeatureLine(
                    icon: Icons.style_rounded,
                    text: 'Interactive flashcards & 4 quiz modes',
                  ),
                  const SizedBox(height: AppConstants.spaceSm),
                  const _BrandFeatureLine(
                    icon: Icons.bookmark_rounded,
                    text: 'Personal saved decks & daily streak goals',
                  ),
                  const Spacer(),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.12),
                      borderRadius:
                          BorderRadius.circular(AppConstants.radiusPill),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.2),
                      ),
                    ),
                    child: const Text(
                      'Local offline demo accounts • Ready anytime',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 12,
                        fontWeight: FontWeight.w600,
                      ),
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
}

class _BrandFeatureLine extends StatelessWidget {
  const _BrandFeatureLine({
    required this.icon,
    required this.text,
  });

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 34,
          height: 34,
          decoration: BoxDecoration(
            color: Colors.white.withValues(alpha: 0.14),
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(icon, size: 18, color: const Color(0xFF7CEBC5)),
        ),
        const SizedBox(width: AppConstants.spaceSm),
        Expanded(
          child: Text(
            text,
            style: context.textTheme.bodyMedium?.copyWith(
              color: Colors.white,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }
}

class _AuthFormPanel extends StatelessWidget {
  const _AuthFormPanel({
    required this.mode,
    required this.controller,
    required this.onModeChanged,
    required this.showCompactHeader,
  });

  final AuthMode mode;
  final OpporController controller;
  final ValueChanged<AuthMode> onModeChanged;
  final bool showCompactHeader;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final isLogin = mode == AuthMode.login;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (showCompactHeader) ...[
          Row(
            children: [
              Container(
                width: 44,
                height: 44,
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    colors: <Color>[oppor.heroStart, oppor.heroEnd],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(14),
                ),
                child: const OpporaLogoMark(size: 44),
              ),
              const SizedBox(width: AppConstants.spaceSm),
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppConstants.appName,
                    style: context.textTheme.titleLarge?.copyWith(
                      fontWeight: FontWeight.w900,
                      letterSpacing: 1.8,
                    ),
                  ),
                  Text(
                    '${AppConstants.domainName} Learning Studio',
                    style: context.textTheme.labelSmall?.copyWith(
                      color: context.colors.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const Spacer(),
              IconButton.outlined(
                tooltip: 'Switch theme',
                onPressed: controller.cycleThemeMode,
                icon: Icon(
                  switch (controller.themeMode) {
                    ThemeMode.light => Icons.light_mode_outlined,
                    ThemeMode.dark => Icons.dark_mode_outlined,
                    ThemeMode.system => Icons.brightness_auto_outlined,
                  },
                  size: 20,
                ),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceLg),
        ],

        // Headline
        AnimatedSwitcher(
          duration: AppConstants.fastDuration,
          child: Align(
            key: ValueKey<AuthMode>(mode),
            alignment: Alignment.centerLeft,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  isLogin ? 'Welcome back' : 'Create your account',
                  style: context.textTheme.headlineMedium?.copyWith(
                    fontWeight: FontWeight.w900,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  isLogin
                      ? 'Sign in to continue your opposite-words journey.'
                      : 'Start saving words, tracking streaks, and mastering quizzes.',
                  style: context.textTheme.bodyMedium?.copyWith(
                    color: context.colors.onSurfaceVariant,
                  ),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),

        // Mode switcher pill
        Container(
          padding: const EdgeInsets.all(4),
          decoration: BoxDecoration(
            color: context.colors.surfaceContainerHighest.withValues(alpha: 0.65),
            borderRadius: BorderRadius.circular(AppConstants.radiusMd),
            border: Border.all(color: oppor.cardBorder),
          ),
          child: Row(
            children: [
              Expanded(
                child: _ModeTabButton(
                  label: 'Sign In',
                  selected: isLogin,
                  onTap: () => onModeChanged(AuthMode.login),
                ),
              ),
              Expanded(
                child: _ModeTabButton(
                  label: 'Sign Up',
                  selected: !isLogin,
                  onTap: () => onModeChanged(AuthMode.signUp),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: AppConstants.spaceLg),

        // Main card containing active form
        Card(
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(AppConstants.radiusXl),
            side: BorderSide(color: oppor.cardBorder),
          ),
          child: Padding(
            padding: const EdgeInsets.all(AppConstants.spaceLg),
            child: AnimatedSwitcher(
              duration: const Duration(milliseconds: 280),
              switchInCurve: Curves.easeOutCubic,
              switchOutCurve: Curves.easeInCubic,
              transitionBuilder: (child, animation) => FadeTransition(
                opacity: animation,
                child: child,
              ),
              child: isLogin
                  ? _LoginForm(
                      key: const ValueKey<String>('login-form'),
                      controller: controller,
                      onSwitchToSignUp: () => onModeChanged(AuthMode.signUp),
                    )
                  : _SignUpForm(
                      key: const ValueKey<String>('signup-form'),
                      controller: controller,
                      onSwitchToLogin: () => onModeChanged(AuthMode.login),
                    ),
            ),
          ),
        ),
        const SizedBox(height: AppConstants.spaceMd),

        // OR Divider + Guest mode
        Row(
          children: [
            const Expanded(child: Divider()),
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: AppConstants.spaceSm,
              ),
              child: Text(
                'OR',
                style: context.textTheme.labelSmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                  fontWeight: FontWeight.w700,
                  letterSpacing: 1.0,
                ),
              ),
            ),
            const Expanded(child: Divider()),
          ],
        ),
        const SizedBox(height: AppConstants.spaceMd),
        OutlinedButton.icon(
          onPressed: controller.continueAsGuest,
          style: OutlinedButton.styleFrom(
            minimumSize: const Size(0, 50),
          ),
          icon: const Icon(Icons.explore_outlined, size: 19),
          label: const Text('Continue as Guest'),
        ),
        const SizedBox(height: AppConstants.spaceSm),
        Text(
          'Offline demo authentication stores account details locally on this device.',
          textAlign: TextAlign.center,
          style: context.textTheme.labelSmall?.copyWith(
            color: context.colors.onSurfaceVariant,
          ),
        ),
      ],
    );
  }
}

class _ModeTabButton extends StatelessWidget {
  const _ModeTabButton({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Material(
      color: selected
          ? Theme.of(context).cardTheme.color
          : Colors.transparent,
      borderRadius: BorderRadius.circular(AppConstants.radiusSm + 1),
      elevation: selected ? 1 : 0,
      shadowColor: Colors.black.withValues(alpha: 0.08),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(AppConstants.radiusSm + 1),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: 11),
          child: Center(
            child: Text(
              label,
              style: context.textTheme.labelLarge?.copyWith(
                fontWeight: selected ? FontWeight.w800 : FontWeight.w600,
                color: selected
                    ? oppor.wordAccent
                    : context.colors.onSurfaceVariant,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _LoginForm extends StatefulWidget {
  const _LoginForm({
    super.key,
    required this.controller,
    required this.onSwitchToSignUp,
  });

  final OpporController controller;
  final VoidCallback onSwitchToSignUp;

  @override
  State<_LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<_LoginForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  bool _rememberMe = true;
  bool _submitting = false;
  bool _autoValidate = false;
  String? _errorMessage;

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _autoValidate = true;
      _errorMessage = null;
    });

    if (!_formKey.currentState!.validate()) return;

    setState(() => _submitting = true);
    final error = await widget.controller.signIn(
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errorMessage = error;
    });
  }

  void _showForgotPasswordInfo() {
    showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Reset password'),
        content: const Text(
          'OPPOR uses offline local demo accounts in this build. '
          'If you forgot your demo password, you can create a new account or '
          'continue as a guest without losing saved learning words.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: const Text('Got it'),
          ),
          FilledButton(
            onPressed: () {
              Navigator.of(context).pop();
              widget.onSwitchToSignUp();
            },
            child: const Text('Create Account'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Form(
      key: _formKey,
      autovalidateMode: _autoValidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            _ErrorBanner(message: _errorMessage!),
            const SizedBox(height: AppConstants.spaceMd),
          ],
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            validator: FormValidators.validateEmail,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'alex@example.com',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.done,
            autofillHints: const <String>[AutofillHints.password],
            validator: FormValidators.validatePassword,
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'Enter your password',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spaceXs),
          Row(
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _rememberMe,
                  onChanged: (val) =>
                      setState(() => _rememberMe = val ?? true),
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () => setState(() => _rememberMe = !_rememberMe),
                  child: Text(
                    'Keep me signed in',
                    style: context.textTheme.bodySmall?.copyWith(
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
              TextButton(
                onPressed: _showForgotPasswordInfo,
                style: TextButton.styleFrom(
                  padding: const EdgeInsets.symmetric(horizontal: 6),
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Forgot?'),
              ),
            ],
          ),
          const SizedBox(height: AppConstants.spaceLg),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 52),
              backgroundColor: oppor.wordAccent,
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF0E121B)
                  : Colors.white,
            ),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.login_rounded, size: 19),
            label: Text(_submitting ? 'Signing In...' : 'Sign In'),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'New to OPPOR? ',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              GestureDetector(
                onTap: widget.onSwitchToSignUp,
                child: Text(
                  'Create an account',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: oppor.wordAccent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _SignUpForm extends StatefulWidget {
  const _SignUpForm({
    super.key,
    required this.controller,
    required this.onSwitchToLogin,
  });

  final OpporController controller;
  final VoidCallback onSwitchToLogin;

  @override
  State<_SignUpForm> createState() => _SignUpFormState();
}

class _SignUpFormState extends State<_SignUpForm> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _emailController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();
  final TextEditingController _confirmController = TextEditingController();

  bool _obscurePassword = true;
  bool _obscureConfirm = true;
  bool _acceptedTerms = false;
  bool _termsError = false;
  bool _submitting = false;
  bool _autoValidate = false;
  String? _errorMessage;

  @override
  void dispose() {
    _nameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    FocusScope.of(context).unfocus();
    setState(() {
      _autoValidate = true;
      _errorMessage = null;
      _termsError = !_acceptedTerms;
    });

    final formValid = _formKey.currentState!.validate();
    if (!formValid || !_acceptedTerms) return;

    setState(() => _submitting = true);
    final error = await widget.controller.signUp(
      name: _nameController.text,
      email: _emailController.text,
      password: _passwordController.text,
    );

    if (!mounted) return;
    setState(() {
      _submitting = false;
      _errorMessage = error;
    });
  }

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final strength =
        FormValidators.evaluatePasswordStrength(_passwordController.text);

    return Form(
      key: _formKey,
      autovalidateMode: _autoValidate
          ? AutovalidateMode.onUserInteraction
          : AutovalidateMode.disabled,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          if (_errorMessage != null) ...[
            _ErrorBanner(message: _errorMessage!),
            const SizedBox(height: AppConstants.spaceMd),
          ],
          TextFormField(
            controller: _nameController,
            textCapitalization: TextCapitalization.words,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.name],
            validator: FormValidators.validateFullName,
            decoration: const InputDecoration(
              labelText: 'Full Name',
              hintText: 'Maya Krishnan',
              prefixIcon: Icon(Icons.person_outline_rounded),
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          TextFormField(
            controller: _emailController,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.email],
            validator: FormValidators.validateEmail,
            decoration: const InputDecoration(
              labelText: 'Email Address',
              hintText: 'maya@example.com',
              prefixIcon: Icon(Icons.mail_outline_rounded),
            ),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          TextFormField(
            controller: _passwordController,
            obscureText: _obscurePassword,
            textInputAction: TextInputAction.next,
            autofillHints: const <String>[AutofillHints.newPassword],
            onChanged: (_) => setState(() {}),
            validator: (val) =>
                FormValidators.validatePassword(val, strict: true),
            decoration: InputDecoration(
              labelText: 'Password',
              hintText: 'At least 8 chars, A–Z & 0–9',
              prefixIcon: const Icon(Icons.lock_outline_rounded),
              suffixIcon: IconButton(
                tooltip: _obscurePassword ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscurePassword = !_obscurePassword),
                icon: Icon(
                  _obscurePassword
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          if (strength.level != PasswordStrengthLevel.empty) ...[
            const SizedBox(height: AppConstants.spaceXs),
            _PasswordStrengthMeter(strength: strength),
          ],
          const SizedBox(height: AppConstants.spaceMd),
          TextFormField(
            controller: _confirmController,
            obscureText: _obscureConfirm,
            textInputAction: TextInputAction.done,
            validator: (val) => FormValidators.validateConfirmPassword(
              val,
              _passwordController.text,
            ),
            onFieldSubmitted: (_) => _submit(),
            decoration: InputDecoration(
              labelText: 'Confirm Password',
              hintText: 'Re-enter your password',
              prefixIcon: const Icon(Icons.verified_user_outlined),
              suffixIcon: IconButton(
                tooltip: _obscureConfirm ? 'Show password' : 'Hide password',
                onPressed: () =>
                    setState(() => _obscureConfirm = !_obscureConfirm),
                icon: Icon(
                  _obscureConfirm
                      ? Icons.visibility_outlined
                      : Icons.visibility_off_outlined,
                ),
              ),
            ),
          ),
          const SizedBox(height: AppConstants.spaceSm),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              SizedBox(
                width: 24,
                height: 24,
                child: Checkbox(
                  value: _acceptedTerms,
                  isError: _termsError,
                  onChanged: (val) {
                    setState(() {
                      _acceptedTerms = val ?? false;
                      if (_acceptedTerms) _termsError = false;
                    });
                  },
                ),
              ),
              const SizedBox(width: 8),
              Expanded(
                child: GestureDetector(
                  onTap: () {
                    setState(() {
                      _acceptedTerms = !_acceptedTerms;
                      if (_acceptedTerms) _termsError = false;
                    });
                  },
                  child: Text(
                    'I agree to store my learning profile locally on this device.',
                    style: context.textTheme.bodySmall?.copyWith(
                      color: _termsError
                          ? oppor.danger
                          : context.colors.onSurfaceVariant,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
          if (_termsError)
            Padding(
              padding: const EdgeInsets.only(left: 32, top: 4),
              child: Text(
                'Please accept to create your account',
                style: context.textTheme.labelSmall?.copyWith(
                  color: oppor.danger,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ),
          const SizedBox(height: AppConstants.spaceLg),
          FilledButton.icon(
            onPressed: _submitting ? null : _submit,
            style: FilledButton.styleFrom(
              minimumSize: const Size(0, 52),
              backgroundColor: oppor.oppositeAccent,
              foregroundColor: Theme.of(context).brightness == Brightness.dark
                  ? const Color(0xFF0E121B)
                  : Colors.white,
            ),
            icon: _submitting
                ? const SizedBox(
                    width: 18,
                    height: 18,
                    child: CircularProgressIndicator(strokeWidth: 2.2),
                  )
                : const Icon(Icons.person_add_alt_1_rounded, size: 19),
            label: Text(_submitting ? 'Creating Account...' : 'Create Account'),
          ),
          const SizedBox(height: AppConstants.spaceMd),
          Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                'Already have an account? ',
                style: context.textTheme.bodySmall?.copyWith(
                  color: context.colors.onSurfaceVariant,
                ),
              ),
              GestureDetector(
                onTap: widget.onSwitchToLogin,
                child: Text(
                  'Sign in',
                  style: context.textTheme.labelLarge?.copyWith(
                    color: oppor.oppositeAccent,
                    fontWeight: FontWeight.w800,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _PasswordStrengthMeter extends StatelessWidget {
  const _PasswordStrengthMeter({required this.strength});

  final PasswordStrengthResult strength;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    final activeColor = switch (strength.level) {
      PasswordStrengthLevel.empty => oppor.cardBorder,
      PasswordStrengthLevel.weak => oppor.danger,
      PasswordStrengthLevel.fair => oppor.warning,
      PasswordStrengthLevel.good => oppor.wordAccent,
      PasswordStrengthLevel.strong => oppor.success,
    };

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            for (var i = 1; i <= 4; i++) ...[
              Expanded(
                child: AnimatedContainer(
                  duration: AppConstants.fastDuration,
                  height: 5,
                  decoration: BoxDecoration(
                    color: i <= strength.level.segments
                        ? activeColor
                        : oppor.cardBorder,
                    borderRadius:
                        BorderRadius.circular(AppConstants.radiusPill),
                  ),
                ),
              ),
              if (i < 4) const SizedBox(width: 5),
            ],
            const SizedBox(width: 10),
            Text(
              strength.level.label,
              style: context.textTheme.labelSmall?.copyWith(
                color: activeColor,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        Wrap(
          spacing: 6,
          runSpacing: 4,
          children: [
            _RuleChip(label: '8+ chars', met: strength.hasMinLength),
            _RuleChip(label: 'Uppercase', met: strength.hasUppercase),
            _RuleChip(label: 'Number', met: strength.hasNumber),
            _RuleChip(label: 'Symbol', met: strength.hasSpecial),
          ],
        ),
      ],
    );
  }
}

class _RuleChip extends StatelessWidget {
  const _RuleChip({required this.label, required this.met});

  final String label;
  final bool met;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(
          met ? Icons.check_circle_rounded : Icons.radio_button_unchecked,
          size: 13,
          color: met ? oppor.success : context.colors.onSurfaceVariant,
        ),
        const SizedBox(width: 3),
        Text(
          label,
          style: context.textTheme.labelSmall?.copyWith(
            color: met ? oppor.success : context.colors.onSurfaceVariant,
            fontWeight: met ? FontWeight.w700 : FontWeight.w500,
          ),
        ),
      ],
    );
  }
}

class _ErrorBanner extends StatelessWidget {
  const _ErrorBanner({required this.message});

  final String message;

  @override
  Widget build(BuildContext context) {
    final oppor = context.opporColors;
    return Container(
      padding: const EdgeInsets.all(AppConstants.spaceSm),
      decoration: BoxDecoration(
        color: oppor.dangerContainer,
        borderRadius: BorderRadius.circular(AppConstants.radiusMd),
        border: Border.all(color: oppor.danger.withValues(alpha: 0.4)),
      ),
      child: Row(
        children: [
          Icon(Icons.error_outline_rounded, color: oppor.danger, size: 20),
          const SizedBox(width: AppConstants.spaceXs),
          Expanded(
            child: Text(
              message,
              style: context.textTheme.bodySmall?.copyWith(
                color: oppor.danger,
                fontWeight: FontWeight.w700,
              ),
            ),
          ),
        ],
      ),
    );
  }
}
