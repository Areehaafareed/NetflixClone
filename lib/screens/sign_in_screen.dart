import 'package:flutter/material.dart';
import 'package:netflix_app/common/app_theme.dart';
import 'package:netflix_app/services/account_backend.dart';
import 'package:netflix_app/services/session.dart';
import 'package:netflix_app/widgets/nightreel_logo.dart';

/// Sign in, or create an account.
class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _form = GlobalKey<FormState>();
  final _email = TextEditingController();
  final _password = TextEditingController();
  final _session = Session.instance;

  bool _creating = false;
  bool _showPassword = false;
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _run(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
    } on AccountException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  void _submit() {
    if (_busy || !_form.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    _run(
      () => _creating
          ? _session.signUp(_email.text, _password.text)
          : _session.signIn(_email.text, _password.text),
    );
  }

  void _resetPassword() {
    final problem = _checkEmail(_email.text);
    if (problem != null) {
      setState(() => _error = "Enter your email above first.");
      return;
    }
    _run(() async {
      await _session.sendPasswordReset(_email.text);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            "If that email has an account, a reset link is on its way.",
          ),
        ),
      );
    });
  }

  static String? _checkEmail(String? value) {
    final ok = RegExp(r"^[^@\s]+@[^@\s]+\.[^@\s]+$").hasMatch(
      (value ?? "").trim(),
    );
    return ok ? null : "Enter an email like name@example.com";
  }

  String? _checkPassword(String? value) {
    if ((value ?? "").isEmpty) return "Enter your password";
    if (_creating && value!.length < 8) return "Use at least 8 characters";
    return null;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(child: _formFields()),
            ),
          ),
        ),
      ),
    );
  }

  Widget _formFields() {
    return Form(
      key: _form,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          const Align(
            alignment: Alignment.centerLeft,
            child: NightreelWordmark(height: 36),
          ),
          const SizedBox(height: 40),
          Text(
            _creating ? "Create your account" : "Welcome back",
            style: pageHeadingStyle,
          ),
          const SizedBox(height: 8),
          Text(
            _creating
                ? "Next you'll pick a plan. No payment is needed."
                : "Sign in to keep watching.",
            style: const TextStyle(color: AppColors.greyText),
          ),
          const SizedBox(height: 24),
          TextFormField(
            controller: _email,
            validator: _checkEmail,
            keyboardType: TextInputType.emailAddress,
            textInputAction: TextInputAction.next,
            autocorrect: false,
            autofillHints: const [AutofillHints.email],
            decoration: const InputDecoration(labelText: "Email"),
          ),
          const SizedBox(height: 14),
          TextFormField(
            controller: _password,
            validator: _checkPassword,
            obscureText: !_showPassword,
            textInputAction: TextInputAction.done,
            onFieldSubmitted: (_) => _submit(),
            autofillHints: [
              _creating ? AutofillHints.newPassword : AutofillHints.password,
            ],
            decoration: InputDecoration(
              labelText: "Password",
              suffixIcon: IconButton(
                tooltip: _showPassword ? "Hide password" : "Show password",
                icon: Icon(
                  _showPassword ? Icons.visibility_off : Icons.visibility,
                  color: AppColors.greyText,
                ),
                onPressed: () =>
                    setState(() => _showPassword = !_showPassword),
              ),
            ),
          ),
          if (_error != null) ...[
            const SizedBox(height: 14),
            Text(_error!, style: const TextStyle(color: Color(0xFFFF9C8F))),
          ],
          const SizedBox(height: 22),
          FilledButton(
            onPressed: _busy ? null : _submit,
            child: _busy
                ? const SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.5),
                  )
                : Text(_creating ? "Create account" : "Sign in"),
          ),
          if (!_creating && _session.backend.canResetPassword)
            TextButton(
              onPressed: _busy ? null : _resetPassword,
              child: const Text("Forgot password?"),
            ),
          const SizedBox(height: 10),
          TextButton(
            onPressed: _busy
                ? null
                : () => setState(() {
                      _creating = !_creating;
                      _error = null;
                      _form.currentState!.reset();
                    }),
            child: Text(
              _creating
                  ? "I already have an account"
                  : "New here? Create an account",
              style: const TextStyle(color: Colors.white),
            ),
          ),
        ],
      ),
    );
  }
}
