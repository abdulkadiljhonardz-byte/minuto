import 'package:flutter/material.dart';
import 'package:intelligent_mobile_based_reminder_system/controllers/app_controller.dart';
import 'package:intelligent_mobile_based_reminder_system/theme/app_palette.dart';

class AuthScreen extends StatefulWidget {
  const AuthScreen({
    super.key,
    required this.controller,
  });

  final AppController controller;

  @override
  State<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends State<AuthScreen> {
  final _formKey = GlobalKey<FormState>();
  final _fullNameController = TextEditingController();
  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();

  bool _isRegisterMode = true;
  bool _busy = false;

  @override
  void initState() {
    super.initState();
    _isRegisterMode = !widget.controller.hasRegisteredUser;
  }

  @override
  void dispose() {
    _fullNameController.dispose();
    _emailController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    setState(() => _busy = true);
    String? error;
    if (_isRegisterMode) {
      error = await widget.controller.register(
        fullName: _fullNameController.text,
        email: _emailController.text,
        password: _passwordController.text,
      );
    } else {
      error = await widget.controller.login(
        email: _emailController.text,
        password: _passwordController.text,
      );
    }
    if (!mounted) {
      return;
    }
    setState(() => _busy = false);

    if (error != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(error)),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final canToggle = widget.controller.hasRegisteredUser;

    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: <Color>[AppPalette.background, AppPalette.backgroundAlt],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(24),
            children: <Widget>[
              const SizedBox(height: 28),
              const Icon(
                Icons.lock_person_rounded,
                size: 72,
                color: AppPalette.primary,
              ),
              const SizedBox(height: 20),
              const Text(
                'Welcome to Minuto',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: AppPalette.textLight,
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  height: 1.1,
                ),
              ),
              const SizedBox(height: 12),
              Text(
                _isRegisterMode
                    ? 'Create a local account stored on this device only.'
                    : 'Sign in using the account you already created on this device.',
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: AppPalette.textMuted,
                  fontSize: 16,
                ),
              ),
              const SizedBox(height: 30),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(22),
                  child: Form(
                    key: _formKey,
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        if (_isRegisterMode) ...<Widget>[
                          TextFormField(
                            controller: _fullNameController,
                            textCapitalization: TextCapitalization.words,
                            decoration: const InputDecoration(
                              labelText: 'Full Name',
                            ),
                            validator: (value) {
                              if (value == null || value.trim().isEmpty) {
                                return 'Enter your full name.';
                              }
                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                        ],
                        TextFormField(
                          controller: _emailController,
                          keyboardType: TextInputType.emailAddress,
                          decoration: const InputDecoration(
                            labelText: 'Email Address',
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter your email address.';
                            }
                            if (!value.contains('@')) {
                              return 'Enter a valid email address.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 14),
                        TextFormField(
                          controller: _passwordController,
                          obscureText: true,
                          decoration: const InputDecoration(
                            labelText: 'Password',
                          ),
                          validator: (value) {
                            if (value == null || value.isEmpty) {
                              return 'Enter your password.';
                            }
                            if (_isRegisterMode && value.length < 6) {
                              return 'Use at least 6 characters.';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 24),
                        SizedBox(
                          width: double.infinity,
                          child: FilledButton(
                            onPressed: _busy ? null : _submit,
                            style: FilledButton.styleFrom(
                              padding: const EdgeInsets.symmetric(vertical: 18),
                            ),
                            child: Text(_busy
                                ? 'Please wait...'
                                : _isRegisterMode
                                    ? 'Create Account'
                                    : 'Login'),
                          ),
                        ),
                        if (canToggle) ...<Widget>[
                          const SizedBox(height: 14),
                          Center(
                            child: TextButton(
                              onPressed: () {
                                setState(
                                    () => _isRegisterMode = !_isRegisterMode);
                              },
                              child: Text(
                                _isRegisterMode
                                    ? 'Already have an account? Login'
                                    : 'Need another local account? Register',
                                style: const TextStyle(
                                  color: AppPalette.primary,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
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
