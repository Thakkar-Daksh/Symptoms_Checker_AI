import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/common.dart';
import '../routes.dart'; // <- changed: import routes, not main

class LoginPageWrapper extends StatelessWidget {
  const LoginPageWrapper({super.key});
  @override
  Widget build(BuildContext context) => const LoginPage();
}

class LoginPage extends StatefulWidget {
  const LoginPage({super.key});
  @override
  State<LoginPage> createState() => _LoginPageState();
}

// Helper: simple email format validation.
bool _isValidEmail(String email) {
  final pattern = r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$';
  return RegExp(pattern).hasMatch(email);
}

class _LoginPageState extends State<LoginPage> {
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  bool _obscure = true;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    super.dispose();
  }

  Future<void> _debugShowStoredData() async {
    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final savedPass = prefs.getString('saved_pass');
    final savedName = prefs.getString('saved_name');

    if (!mounted) return;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Debug: Stored Data'),
        content: Text(
          'Email: ${savedEmail ?? "NOT SET"}\n'
          'Password: ${savedPass ?? "NOT SET"}\n'
          'Name: ${savedName ?? "NOT SET"}',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Close'),
          ),
        ],
      ),
    );
  }

  Future<void> _login(BuildContext context) async {
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;

    if (email.isEmpty || pass.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    if (!_isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final savedEmail = prefs.getString('saved_email');
    final savedPass = prefs.getString('saved_pass');

    // Debug: Print to console
    print('🔍 Login attempt:');
    print('   Input email: $email');
    print('   Input pass: $pass');
    print('   Saved email: $savedEmail');
    print('   Saved pass: $savedPass');

    if (savedEmail == null || savedPass == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No account found. Please register first.'),
          duration: Duration(seconds: 3),
        ),
      );
      return;
    }

    if (email != savedEmail || pass != savedPass) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Invalid credentials')));
      return;
    }

    await prefs.setBool('logged_in', true);
    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(routeHome);
  }

  @override
  Widget build(BuildContext context) {
    final double maxWidth = MediaQuery.of(context).size.width > 700
        ? 700
        : MediaQuery.of(context).size.width * 0.92;
    return Scaffold(
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Welcome Back',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 24,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Log in to continue',
                  textAlign: TextAlign.center,
                  style: TextStyle(color: kHintColor, fontSize: 14),
                ),
                const SizedBox(height: 24),
                AnimatedInput(
                  controller: _emailCtrl,
                  focusNode: _emailFocus,
                  hint: 'Email address',
                  keyboardType: TextInputType.emailAddress,
                ),
                const SizedBox(height: 12),
                AnimatedInput(
                  controller: _passCtrl,
                  focusNode: _passFocus,
                  hint: 'Password',
                  obscure: _obscure,
                  suffix: IconButton(
                    visualDensity: VisualDensity.compact,
                    splashRadius: 20,
                    onPressed: () => setState(() => _obscure = !_obscure),
                    icon: Icon(
                      _obscure ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton(
                    onPressed: () => ScaffoldMessenger.of(context).showSnackBar(
                      const SnackBar(content: Text('Forgot password tapped')),
                    ),
                    style: TextButton.styleFrom(
                      padding: EdgeInsets.zero,
                      minimumSize: const Size(44, 22),
                      tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                    ),
                    child: const Text(
                      'Forgot Password?',
                      style: TextStyle(color: Color(0xFF9AB0FF)),
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                GradientButton(onTap: () => _login(context), label: 'Log in'),
                const SizedBox(height: 16),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Don\'t have an account?',
                      style: TextStyle(color: kHintColor),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () =>
                          Navigator.of(context).pushNamed(routeRegister),
                      child: const Text(
                        'Register',
                        style: TextStyle(
                          color: Color(0xFF9AB0FF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                // Debug button - remove in production
                TextButton(
                  onPressed: _debugShowStoredData,
                  style: TextButton.styleFrom(foregroundColor: Colors.grey),
                  child: const Text(
                    '🔍 Debug: Show Stored Data',
                    style: TextStyle(fontSize: 12),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
