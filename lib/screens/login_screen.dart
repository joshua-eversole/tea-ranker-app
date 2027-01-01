import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../data/tea_repository.dart';
import '../l10n/chrome.dart';
import '../theme/tokens.dart';
import '../widgets/phone_frame.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _email = TextEditingController();
  final _password = TextEditingController();
  bool _busy = false;
  String? _error;

  @override
  void dispose() {
    _email.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await Supabase.instance.client.auth.signInWithPassword(
        email: _email.text.trim(),
        password: _password.text,
      );
      if (mounted) context.go('/');
    } on AuthException catch (e) {
      setState(() => _error = authSignInMessage(e));
    } catch (e) {
      setState(
        () => _error = tr(context, (l) => l.signInFailed, 'Couldn’t sign in. Try again.'),
      );
    } finally {
      if (mounted) setState(() => _busy = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final tokens = TeaThemeTokens.of(context);
    return PhoneFrame(
      child: Scaffold(
        backgroundColor: tokens.canvas,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: [
              Text('Tea Ranker', style: Theme.of(context).textTheme.titleLarge),
              const SizedBox(height: 8),
              Text(
                tr(context, (l) => l.signInSubtitle, 'Sign in to your boba diary.'),
                style: TextStyle(color: tokens.muted),
              ),
              const SizedBox(height: 28),
              TextField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                autofillHints: const [AutofillHints.email],
                decoration: InputDecoration(
                  labelText: tr(context, (l) => l.email, 'Email'),
                ),
              ),
              const SizedBox(height: 12),
              TextField(
                controller: _password,
                obscureText: true,
                autofillHints: const [AutofillHints.password],
                decoration: InputDecoration(
                  labelText: tr(context, (l) => l.password, 'Password'),
                ),
              ),
              if (_error != null) ...[
                const SizedBox(height: 12),
                Text(_error!, style: const TextStyle(color: AppColors.gradeD)),
              ],
              const SizedBox(height: 24),
              FilledButton(
                onPressed: _busy ? null : _submit,
                child: Text(
                  _busy
                      ? tr(context, (l) => l.signingIn, 'Signing in…')
                      : tr(context, (l) => l.signIn, 'Sign in'),
                ),
              ),
              const SizedBox(height: 12),
              TextButton(
                onPressed: () => context.go('/signup'),
                child: Text(
                  tr(context, (l) => l.needAccount, 'Need an account? Sign up'),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
