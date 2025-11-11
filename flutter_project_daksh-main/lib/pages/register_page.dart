import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../widgets/common.dart';
import '../routes.dart'; // <- changed: import routes instead of main

class RegisterPageWrapper extends StatelessWidget {
  const RegisterPageWrapper({super.key});
  @override
  Widget build(BuildContext context) => const RegisterPage();
}

class RegisterPage extends StatefulWidget {
  const RegisterPage({super.key});
  @override
  State<RegisterPage> createState() => _RegisterPageState();
}

// Helper: simple email format validation.
bool _isValidEmail(String email) {
  final pattern = r'^[\w\.\-]+@([\w\-]+\.)+[a-zA-Z]{2,}$';
  return RegExp(pattern).hasMatch(email);
}

class _RegisterPageState extends State<RegisterPage> {
  final TextEditingController _nameCtrl = TextEditingController();
  final TextEditingController _emailCtrl = TextEditingController();
  final TextEditingController _passCtrl = TextEditingController();
  final TextEditingController _confirmCtrl = TextEditingController();

  final FocusNode _nameFocus = FocusNode();
  final FocusNode _emailFocus = FocusNode();
  final FocusNode _passFocus = FocusNode();
  final FocusNode _confirmFocus = FocusNode();

  bool _obscurePass = true;
  bool _obscureConfirm = true;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    _nameFocus.dispose();
    _emailFocus.dispose();
    _passFocus.dispose();
    _confirmFocus.dispose();
    super.dispose();
  }

  Future<void> _signup(BuildContext context) async {
    final name = _nameCtrl.text.trim();
    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text;
    final confirm = _confirmCtrl.text;

    // Basic required-field validation.
    if (name.isEmpty || email.isEmpty || pass.isEmpty || confirm.isEmpty) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Please fill all fields')));
      return;
    }

    // Email format check.
    if (!_isValidEmail(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Please enter a valid email address')),
      );
      return;
    }

    // Simple password rules (example).
    if (pass.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Password must be at least 6 characters')),
      );
      return;
    }
    if (pass != confirm) {
      ScaffoldMessenger.of(
        context,
      ).showSnackBar(const SnackBar(content: Text('Passwords do not match')));
      return;
    }

    final prefs = await SharedPreferences.getInstance();
    final existingEmail = prefs.getString('saved_email');

    // If an account already exists, prompt user to login instead.
    if (existingEmail != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: const Text('An account already exists.'),
          action: SnackBarAction(
            label: 'Log in',
            onPressed: () {
              Navigator.of(context).pushReplacementNamed(routeLogin);
            },
          ),
        ),
      );
      return;
    }

    // Persist credentials (note: not secure for production).
    await prefs.setString('saved_email', email);
    await prefs.setString('saved_pass', pass);
    await prefs.setString('saved_name', name);
    await prefs.setBool('logged_in', true);

    // Debug: Verify data was saved
    print('✅ Registration successful:');
    print('   Saved email: ${prefs.getString('saved_email')}');
    print('   Saved pass: ${prefs.getString('saved_pass')}');
    print('   Saved name: ${prefs.getString('saved_name')}');

    if (!mounted) return;
    Navigator.of(context).pushReplacementNamed(routeHome);
  }

  @override
  Widget build(BuildContext context) {
    final double maxWidth = MediaQuery.of(context).size.width > 700
        ? 700
        : MediaQuery.of(context).size.width * 0.92;
    return Scaffold(
      appBar: AppBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        toolbarHeight: 56,
        iconTheme: const IconThemeData(color: Colors.white),
      ),
      body: Center(
        child: ConstrainedBox(
          constraints: BoxConstraints(maxWidth: maxWidth),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 22),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                const Text(
                  'Create Account',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    fontSize: 22,
                  ),
                ),
                const SizedBox(height: 8),
                const Text(
                  'Join us today',
                  style: TextStyle(color: kHintColor, fontSize: 14),
                ),
                const SizedBox(height: 20),
                AnimatedInput(
                  controller: _nameCtrl,
                  focusNode: _nameFocus,
                  hint: 'Full Name',
                ),
                const SizedBox(height: 12),
                AnimatedInput(
                  controller: _emailCtrl,
                  focusNode: _emailFocus,
                  hint: 'Email',
                ),
                const SizedBox(height: 12),
                AnimatedInput(
                  controller: _passCtrl,
                  focusNode: _passFocus,
                  hint: 'Password',
                  obscure: _obscurePass,
                  suffix: IconButton(
                    visualDensity: VisualDensity.compact,
                    splashRadius: 20,
                    onPressed: () =>
                        setState(() => _obscurePass = !_obscurePass),
                    icon: Icon(
                      _obscurePass ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
                const SizedBox(height: 12),
                AnimatedInput(
                  controller: _confirmCtrl,
                  focusNode: _confirmFocus,
                  hint: 'Confirm Password',
                  obscure: _obscureConfirm,
                  suffix: IconButton(
                    visualDensity: VisualDensity.compact,
                    splashRadius: 20,
                    onPressed: () =>
                        setState(() => _obscureConfirm = !_obscureConfirm),
                    icon: Icon(
                      _obscureConfirm ? Icons.visibility_off : Icons.visibility,
                      color: Colors.grey.shade300,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                GradientButton(onTap: () => _signup(context), label: 'Sign up'),
                const SizedBox(height: 14),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Text(
                      'Already have an account?',
                      style: TextStyle(color: kHintColor),
                    ),
                    const SizedBox(width: 6),
                    GestureDetector(
                      onTap: () => Navigator.of(context).pop(),
                      child: const Text(
                        'Log in',
                        style: TextStyle(
                          color: Color(0xFF9AB0FF),
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
