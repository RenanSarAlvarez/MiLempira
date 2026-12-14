import 'package:material_ui/material_ui.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';

import '../repositories/auth_repository.dart';

enum AuthMode { login, register, reset }

class AuthScreen extends ConsumerStatefulWidget {
  final AuthMode mode;

  const AuthScreen({super.key, required this.mode});

  @override
  ConsumerState<AuthScreen> createState() => _AuthScreenState();
}

class _AuthScreenState extends ConsumerState<AuthScreen> {
  final _formKey = GlobalKey<FormState>();

  final _emailController = TextEditingController();
  final _passwordController = TextEditingController();
  final _confirmController = TextEditingController();

  bool _loading = false;
  bool _obscurePassword = true;

  bool get _isRegister => widget.mode == AuthMode.register;
  bool get _isReset => widget.mode == AuthMode.reset;

  String get _title {
    switch (widget.mode) {
      case AuthMode.login:
        return 'Bienvenido de nuevo';
      case AuthMode.register:
        return 'Crea tu cuenta';
      case AuthMode.reset:
        return 'Recuperar contraseña';
    }
  }

  @override
  void dispose() {
    _emailController.dispose();
    _passwordController.dispose();
    _confirmController.dispose();
    super.dispose();
  }

  void _showMessage(String message) {
    if (!mounted) return;

    ScaffoldMessenger.of(context)
        .showSnackBar(SnackBar(content: Text(message)));
  }

  String _authError(FirebaseAuthException error) {
    switch (error.code) {
      case 'invalid-email':
        return 'El correo electrónico no es válido.';
      case 'email-already-in-use':
        return 'Ya existe una cuenta con este correo.';
      case 'weak-password':
        return 'La contraseña no es suficientemente segura.';
      case 'invalid-credential':
      case 'wrong-password':
      case 'user-not-found':
        return 'Correo o contraseña incorrectos.';
      case 'too-many-requests':
        return 'Demasiados intentos. Intenta más tarde.';
      case 'network-request-failed':
        return 'Comprueba tu conexión a internet.';
      default:
        return 'No se pudo completar la operación.';
    }
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;

    setState(() => _loading = true);

    final repository = ref.read(authRepositoryProvider);

    try {
      if (_isReset) {
        await repository.resetPassword(_emailController.text);

        _showMessage('Si existe una cuenta, recibirás un correo.');
      } else if (_isRegister) {
        await repository.register(
          email: _emailController.text,
          password: _passwordController.text,
        );
      } else {
        await repository.signIn(
          email: _emailController.text,
          password: _passwordController.text,
        );
      }
    } on FirebaseAuthException catch (error) {
      if (_isReset && error.code == 'user-not-found') {
        _showMessage('Si existe una cuenta, recibirás un correo.');
      } else {
        _showMessage(_authError(error));
      }
    } catch (_) {
      _showMessage('Ocurrió un error inesperado.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        leading: IconButton(
          onPressed: _loading ? null : () => context.go('/'),
          icon: const Icon(Icons.arrow_back),
        ),
        title: const Text('MiLempira'),
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Form(
                key: _formKey,
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    Icon(
                      Icons.account_balance_wallet_rounded,
                      size: 75,
                      color: theme.colorScheme.primary,
                    ),
                    const SizedBox(height: 24),

                    Text(
                      _title,
                      textAlign: TextAlign.center,
                      style: theme.textTheme.headlineSmall?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),

                    const SizedBox(height: 32),

                    TextFormField(
                      controller: _emailController,
                      enabled: !_loading,
                      keyboardType: TextInputType.emailAddress,
                      autofillHints: const [AutofillHints.email],
                      decoration: const InputDecoration(
                        labelText: 'Correo electrónico',
                        prefixIcon: Icon(Icons.email_outlined),
                      ),
                      validator: (value) {
                        final email = value?.trim() ?? '';

                        if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$')
                            .hasMatch(email)) {
                          return 'Ingresa un correo válido.';
                        }

                        return null;
                      },
                    ),

                    if (!_isReset) ...[
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _passwordController,
                        enabled: !_loading,
                        obscureText: _obscurePassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () {
                              setState(() {
                                _obscurePassword = !_obscurePassword;
                              });
                            },
                            icon: Icon(
                              _obscurePassword
                                  ? Icons.visibility_outlined
                                  : Icons.visibility_off_outlined,
                            ),
                          ),
                        ),
                        validator: (value) {
                          if (value == null || value.isEmpty) {
                            return 'Ingresa tu contraseña.';
                          }

                          if (_isRegister && value.length < 8) {
                            return 'Utiliza al menos 8 caracteres.';
                          }

                          return null;
                        },
                      ),
                    ],

                    if (_isRegister) ...[
                      const SizedBox(height: 16),

                      TextFormField(
                        controller: _confirmController,
                        enabled: !_loading,
                        obscureText: _obscurePassword,
                        decoration: const InputDecoration(
                          labelText: 'Confirmar contraseña',
                          prefixIcon: Icon(Icons.lock_outline),
                        ),
                        validator: (value) {
                          if (value != _passwordController.text) {
                            return 'Las contraseñas no coinciden.';
                          }
                          return null;
                        },
                      ),
                    ],

                    if (widget.mode == AuthMode.login)
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: _loading
                              ? null
                              : () => context.go('/reset-password'),
                          child: const Text('¿Olvidaste tu contraseña?'),
                        ),
                      ),

                    const SizedBox(height: 24),

                    FilledButton(
                      onPressed: _loading ? null : _submit,
                      child: _loading
                          ? const SizedBox(
                              width: 22,
                              height: 22,
                              child: CircularProgressIndicator(strokeWidth: 2),
                            )
                          : Text(
                              _isRegister
                                  ? 'Crear cuenta'
                                  : _isReset
                                  ? 'Enviar correo'
                                  : 'Iniciar sesión',
                            ),
                    ),

                    const SizedBox(height: 16),

                    TextButton(
                      onPressed: _loading
                          ? null
                          : () => context.go(
                              _isRegister || _isReset ? '/login' : '/register',
                            ),
                      child: Text(
                        _isRegister || _isReset
                            ? 'Volver a iniciar sesión'
                            : '¿No tienes cuenta? Regístrate',
                      ),
                    ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
