import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';

import '../../core/providers/auth_provider.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _codeController = TextEditingController();
  String? _formError;

  Future<void> _login() async {
    final email = _emailController.text.trim();
    final password = _passwordController.text;
    if (email.isEmpty || password.isEmpty) {
      setState(() => _formError = 'Enter your email and password.');
      return;
    }
    setState(() => _formError = null);

    final auth = context.read<AuthProvider>();
    final success = await auth.login(email, password);
    if (!mounted) return;
    if (success) {
      context.go('/home');
    } else if (auth.status != AuthStatus.requires2FA) {
      setState(() => _formError = auth.errorMessage ?? 'Login failed.');
    }
  }

  Future<void> _verifyCode() async {
    final code = _codeController.text.trim();
    if (code.isEmpty) {
      setState(() => _formError = 'Enter the 6-digit code from your authenticator app.');
      return;
    }
    setState(() => _formError = null);

    final auth = context.read<AuthProvider>();
    final success = await auth.verifyTwoFactorLogin(code);
    if (!mounted) return;
    if (success) {
      context.go('/home');
    } else {
      setState(() => _formError = auth.errorMessage ?? 'Invalid code.');
    }
  }

  bool get _isLoading =>
      context.read<AuthProvider>().state is AuthAuthenticating;

  // void _login() {
  //   if (_isLoading) return;

  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;

  //   if (email.isEmpty || password.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Please enter email and password.'),
  //         behavior: SnackBarBehavior.floating,
  //       ),
  //     );
  //     return;
  //   }

  //   context.read<AuthProvider>().signInWithEmail(
  //         email: email,
  //         password: password,
  //       );
  // }
  // Future<void> _login() async {
  //   if (_isLoading) return;

  //   final email = _emailController.text.trim();
  //   final password = _passwordController.text;

  //   if (email.isEmpty || password.isEmpty) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       const SnackBar(
  //         content: Text('Please enter email and password.'),
  //         behavior: SnackBarBehavior.floating,
  //       ),
  //     );
  //     return;
  //   }

  //   await context.read<AuthProvider>().signInWithEmail(
  //         email: email,
  //         password: password,
  //       );

  //   if (!mounted) return;

  //   final state = context.read<AuthProvider>().state;

  //   if (state is AuthAuthenticated) {
  //     context.go('/home'); // or '/dashboard'
  //   } else if (state is AuthError) {
  //     ScaffoldMessenger.of(context).showSnackBar(
  //       SnackBar(
  //         content: Text(state.message),
  //         behavior: SnackBarBehavior.floating,
  //       ),
  //     );
  //   }
  // }
  Future<void> _login() async {
    if (_isLoading) return;

    final email = _emailController.text.trim();
    final password = _passwordController.text;

    // Empty field validation
    if (email.isEmpty || password.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter email and password.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Email validation
    final emailRegex = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

    if (!emailRegex.hasMatch(email)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please enter a valid email address.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    // Password validation
    if (password.length < 6) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Password must contain at least 6 characters.'),
          behavior: SnackBarBehavior.floating,
        ),
      );
      return;
    }

    await context.read<AuthProvider>().signInWithEmail(
          email: email,
          password: password,
        );

    if (!mounted) return;

    final state = context.read<AuthProvider>().state;

    if (state is AuthAuthenticated) {
      context.go('/home');
    } else if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  Future<void> _signInWithGoogle() async {
    if (_isLoading) return;

    await context.read<AuthProvider>().signInWithGoogle();

    if (!mounted) return;

    final state = context.read<AuthProvider>().state;
    if (state is AuthAuthenticated) {
      context.go('/home');
    } else if (state is AuthError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(state.message),
          behavior: SnackBarBehavior.floating,
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final needsCode = auth.status == AuthStatus.requires2FA;
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Icon(
                needsCode ? Icons.security : Icons.account_balance_wallet,
                size: 64,
                color: const Color(0xFF2962FF),
              ),
              const SizedBox(height: 16),
              Text(
                'FinWhiz',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.displayLarge?.copyWith(
                      color: const Color(0xFF2962FF),
                      fontSize: 32,
                    ),
              ),
              const SizedBox(height: 8),
              Text(
                needsCode
                    ? 'Enter the code from your authenticator app.'
                    : 'Manage your finances with systematic clarity.',
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.bodyMedium,
              ),
              const SizedBox(height: 48),
              if (needsCode) ...[
                TextField(
                  controller: _codeController,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  autofocus: true,
                  onSubmitted: (_) => _verifyCode(),
                  decoration: const InputDecoration(
                    hintText: '6-digit code',
                    prefixIcon: Icon(Icons.security),
                    counterText: '',
                  ),
                ),
              ] else ...[
                TextField(
                  controller: _emailController,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    hintText: 'Email Address',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                ),
                const SizedBox(height: 16),
                TextField(
                  controller: _passwordController,
                  obscureText: true,
                  onSubmitted: (_) => _login(),
                  decoration: const InputDecoration(
                    hintText: 'Password',
                    prefixIcon: Icon(Icons.lock_outline),
                  ),
                ),
              ],
              if (_formError != null) ...[
                const SizedBox(height: 12),
                Text(
                  _formError!,
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ],
              const SizedBox(height: 24),
              ElevatedButton(
                onPressed: auth.isLoading ? null : (needsCode ? _verifyCode : _login),
                child: auth.isLoading
                    ? const SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(strokeWidth: 2),
                      )
                    : Text(needsCode ? 'Verify' : 'Login'),
              ),
              const SizedBox(height: 16),
              if (needsCode)
                TextButton(onPressed: _backToLogin, child: const Text('Back to login'))
              else
                TextButton(
                  onPressed: () => context.push('/register'),
                  child: const Text('Don\'t have an account? Sign up'),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _codeController.dispose();
    super.dispose();
  }
}
