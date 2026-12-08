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
    return Scaffold(
      body: Login(),
    );
  }
}
// TickerMode(enabled: true, child: Image.asset('assets/images/logo.gif')),

class Login extends StatelessWidget {
  const Login({super.key});



  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (BuildContext context, BoxConstraints constraints) {

        const double wideLayoutBreakpoint = 600.0; // A breakpoint.

        bool useWideLayout = constraints.maxWidth > wideLayoutBreakpoint;

        return useWideLayout
              ? _buildWideLayout(constraints)
              : _buildNarrowLayout(constraints)
        ;
      },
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
  Widget _buildWideLayout(BoxConstraints constraints) {
    return AnimateGradient(
      primaryBeginGeometry: const AlignmentDirectional(0, 1),
      primaryEndGeometry: const AlignmentDirectional(0, 2),
      secondaryBeginGeometry: const AlignmentDirectional(2, 0),
      secondaryEndGeometry: const AlignmentDirectional(0, -0.8),
      textDirectionForGeometry: TextDirection.rtl,
      primaryColors: const [
        Color.fromARGB(
            255, 5, 75, 207),
        Colors.pinkAccent,
        Colors.deepPurple,
        Colors.deepPurpleAccent
      ],
      secondaryColors: const [
        Colors.white,
        Colors.blueAccent,
        Colors.blue,
        Colors.deepPurple,
      ],
      child: Padding(
        padding: const EdgeInsets.all(64.0),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceAround,
          children: [
             Image.asset("assets/images/logo.gif"),
            Expanded(
              child: Container(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(colors: [
                      Colors.deepPurple,
                      Color.fromARGB(
                        255, 5, 75, 207),
                      Colors.deepPurple,],

                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight)
                  ),
                  child: LoginForm()),
            )
          ],
        ),
      ),
    );
  }

  // A narrow layout, typically for phones in portrait mode.
  Widget _buildNarrowLayout(BoxConstraints constraints) {
    return AnimateGradient(
      primaryBeginGeometry: const AlignmentDirectional(0, 1),
      primaryEndGeometry: const AlignmentDirectional(0, 2),
      secondaryBeginGeometry: const AlignmentDirectional(2, 0),
      secondaryEndGeometry: const AlignmentDirectional(0, -0.8),
      textDirectionForGeometry: TextDirection.rtl,
      primaryColors: const [
        Colors.pink,
        Colors.pinkAccent,
        Colors.white,
      ],
      secondaryColors: const [
        Colors.white,
        Colors.blueAccent,
        Colors.blue,
      ],
      child: Column(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          Image.asset("assets/images/logo.gif"),
          Expanded(child: LoginForm())
        ],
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
    return Padding(
      padding: const EdgeInsets.all(16.0),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center ,
        children: [
          Form(
            key: _formKey, // step 1's key
            child: Column(
                spacing: 16,
                children: [
                  TextFormField(
                  controller: _email,
                  focusNode: _emailFocus,
                  validator: validateEmail,
                  decoration: InputDecoration(
                    labelText: 'Email',
                    filled: true,
                    fillColor: Colors.white70,
                    hoverColor: Colors.white
                  ),
                ),
                TextFormField(
                  controller: _password,
                  obscureText: _obscure,
                  validator: validatePassword,
                  decoration: InputDecoration(
                    labelText: 'Password',
                    filled: true,
                    fillColor: Colors.white70,
                    hoverColor: Colors.white,
                    suffixIcon: IconButton(
                      icon: Icon(_obscure
                          ? Icons.visibility
                          : Icons.visibility_off),
                      onPressed: () =>
                          setState(() => _obscure = !_obscure),
                    ),
                  ),
                ),
                FilledButton(
                  onPressed: _loading ? null : _submit,
                  child: _loading
                      ? const CircularProgressIndicator()
                      : const Text('Sign in'),
                )
              ]
            ),
          )
        ],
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
