import 'package:flutter/material.dart';
import 'package:animate_gradient/animate_gradient.dart';

import 'home_screen.dart';

class Loginscreen extends StatefulWidget {
  const Loginscreen({super.key});

  @override
  State<Loginscreen> createState() => _LoginscreenState();
}

class _LoginscreenState extends State<Loginscreen> {
  @override
  Widget build(BuildContext context) {
    return const Scaffold(
      body: Login(),
    );
  }
}

class Login extends StatelessWidget {
  const Login({super.key});

  @override
  Widget build(BuildContext context) {

    final colorScheme = Theme.of(context).colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;
    //sfinal isDark = false;

    final primaryColors = isDark
        ? [
      colorScheme.onPrimaryFixed,
      colorScheme.primaryContainer,
      colorScheme.surfaceContainerLowest,
      colorScheme.surfaceContainerHigh,
      ] : [
      colorScheme.primary,
      colorScheme.tertiary,
      colorScheme.secondary,
      colorScheme.onPrimaryFixedVariant,
      ];

    final secondaryColors = isDark
        ? [
      colorScheme.surface,
      colorScheme.secondaryContainer,
      colorScheme.surfaceContainerLowest,
      colorScheme.surfaceContainerHighest,
      ] : [
      colorScheme.surfaceContainerLowest,
      colorScheme.primaryContainer,
      colorScheme.secondaryContainer,
      colorScheme.primary,
      ];

    return AnimateGradient(
      primaryBeginGeometry: const AlignmentDirectional(0, 1),
      primaryEndGeometry: const AlignmentDirectional(0, 2),
      secondaryBeginGeometry: const AlignmentDirectional(2, 0),
      secondaryEndGeometry: const AlignmentDirectional(0, -0.8),
      primaryColors: primaryColors,
      secondaryColors: secondaryColors,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          const double wideLayoutBreakpoint = 600.0;
          bool useWideLayout = constraints.maxWidth > wideLayoutBreakpoint;

          return useWideLayout
              ? _buildWideLayout(constraints,isDark)
              : _buildNarrowLayout(constraints, isDark);
        },
      ),
    );
  }
/*
Container(
          decoration: BoxDecoration(
              gradient: LinearGradient(colors: [Colors.blueAccent, Colors.deepPurpleAccent],
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter
              )
          ),
          child:
 */
  // A wide layout, typically for tablets or landscape mode.
  Widget _buildWideLayout(BoxConstraints constraints, bool isDark) {
    return SizedBox.expand(
      child: Padding(
          padding: const EdgeInsets.all(64.0),
          child: SingleChildScrollView(
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Image.asset("assets/images/logo.gif"),
                Expanded(
                  child: Card(
                    elevation: 6,
                    color: isDark
                        ? const Color(0xFF1F1A24).withValues(alpha: 0.9)
                        : Colors.white.withValues(alpha: 0.9),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(24),
                    ),
                    child: const LoginForm(),
                  ),
                )
              ],
                    ),
          ),
      ),
    );
  }
  // A narrow layout, typically for phones in portrait mode.
  Widget _buildNarrowLayout(BoxConstraints constraints, bool isDark) {
    return Center(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset("assets/images/logo.gif", height: 160),
              const SizedBox(height: 24),
              Card(
                elevation: 6,
                color: isDark
                    ? const Color(0xFF1F1A24).withValues(alpha: 0.9)
                    : Colors.white.withValues(alpha: 0.9),
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                child: const LoginForm(),
              ),
            ],
          ),
        ),
    );
  }
}

class LoginForm extends StatefulWidget {
  const LoginForm({super.key});

  @override
  State<LoginForm> createState() => _LoginFormState();
}

class _LoginFormState extends State<LoginForm> {
  final _formKey = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _emailFocus = FocusNode();
  final _passwordFocus = FocusNode();
  bool _canSubmit = false;
  bool _loading = false;
  bool _obscure = true;

  @override
  void initState() {
    super.initState();
    _email.addListener(_update);
    _password.addListener(_update);
  }

  void _update() => setState(() => _canSubmit =
      _email.text.isNotEmpty && _password.text.isNotEmpty);


  //TODO: Add an auth function somewhere to check for the values that got entered. probably a firebase database
  /*
  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _loading = true);
    try {
      //await auth.signIn(_email.text.trim(), _password.text);
      if (!mounted) return; // user may have left
      Navigator.of(context).pushReplacement(
          MaterialPageRoute(builder: (_) => const GameSetupScreen()));
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Sign-in failed')));
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }
   */
  Future<void> _submit() async {
    if (_formKey.currentState != null && !_formKey.currentState!.validate()) return;
    if (!mounted) return;
    Navigator.of(context).pushReplacement(
        MaterialPageRoute(builder: (_) => const HomeScreen()));
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colorScheme = theme.colorScheme;
    final isDark = colorScheme.brightness == Brightness.dark;

    final inputFillColor = isDark
        ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.6)
        : colorScheme.surface.withValues(alpha: 0.9);

    final inputTextStyle = TextStyle(
      color: colorScheme.onSurface,
      fontSize: 16,
    );
    /*
    final theme = Theme.of(context);
final colorScheme = theme.colorScheme;
final isDark = colorScheme.brightness == Brightness.dark;

final cardColor = isDark
    ? colorScheme.surfaceContainerLow.withValues(alpha: 0.92)
    : colorScheme.surfaceContainerLowest.withValues(alpha: 0.95);

final inputFillColor = isDark
    ? colorScheme.surfaceContainerHighest.withValues(alpha: 0.65)
    : colorScheme.surfaceContainerHigh.withValues(alpha: 0.9);
     */

    final inputDecorationTheme = InputDecoration(
      filled: true,
      fillColor: inputFillColor,
      labelStyle: TextStyle(color: colorScheme.onSurfaceVariant),
      hintStyle: TextStyle(color: colorScheme.onSurfaceVariant.withValues(alpha: 0.7)),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.outline.withValues(alpha: 0.5)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.primary, width: 2),
      ),
      errorBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide(color: colorScheme.error),
      ),
    );

    return Padding(
      padding: const EdgeInsets.all(24.0),
      child: Form(
        key: _formKey,
        child: Column(
          mainAxisSize: MainAxisSize.min,
          spacing: 16,
          children: [
            Text(
              'Welcome Back',
              style: theme.textTheme.headlineSmall?.copyWith(
                fontWeight: FontWeight.bold,
                color: colorScheme.onSurfaceVariant,
              ),
            ),
            const SizedBox(height: 8),
            TextFormField(
              controller: _email,
              focusNode: _emailFocus,
              style: inputTextStyle,
              validator: validateEmail,
              decoration: inputDecorationTheme.copyWith(
                labelText: 'Email',
                prefixIcon: Icon(Icons.email_outlined, color: colorScheme.onSurfaceVariant),
              ),
            ),
            TextFormField(
              controller: _password,
              focusNode: _passwordFocus,
              obscureText: _obscure,
              style: inputTextStyle,
              validator: validatePassword,
              decoration: inputDecorationTheme.copyWith(
                labelText: 'Password',
                prefixIcon: Icon(Icons.lock_outline, color: colorScheme.onSurfaceVariant),
                suffixIcon: IconButton(
                  icon: Icon(
                    _obscure ? Icons.visibility : Icons.visibility_off,
                    color: colorScheme.onSurfaceVariant,
                  ),
                  onPressed: () => setState(() => _obscure = !_obscure),
                ),
              ),
            ),
            const SizedBox(height: 8),
            SizedBox(
              width: double.infinity,
              height: 48,
              child: FilledButton(
                onPressed: _loading ? null : _submit,
                child: _loading
                    ? const SizedBox(
                        width: 24,
                        height: 24,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : const Text(
                        'Sign in',
                        style: TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  void dispose() {
    _email.removeListener(_update);
    _password.removeListener(_update);
    _email.dispose();
    _password.dispose();
    _emailFocus.dispose();
    _passwordFocus.dispose();
    super.dispose();
  }
}

String? validateEmail(String? v) {
  if (v == null || v.trim().isEmpty) {
    return 'Email is required';
  }
  final ok = RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
      .hasMatch(v.trim());
  return ok ? null : 'Enter a valid email';
}

String? validatePassword(String? v) {
  if (v == null || v.trim().isEmpty || v.length < 8) {
    return 'At least 8 characters';
  }
  return null;
}
