import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../repositories/auth_repository.dart';

class VerifyEmailScreen extends ConsumerStatefulWidget {
  const VerifyEmailScreen({super.key});

  @override
  ConsumerState<VerifyEmailScreen> createState() => _VerifyEmailScreenState();
}

class _VerifyEmailScreenState extends ConsumerState<VerifyEmailScreen> {
  bool _loading = false;

  void _message(String text) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(text)));
  }

  Future<void> _execute(Future<void> Function() action) async {
    if (_loading) return;

    setState(() => _loading = true);

    try {
      await action();
    } catch (_) {
      _message('No se pudo completar la operación.');
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final repository = ref.read(authRepositoryProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Verificar correo'),
        automaticallyImplyLeading: false,
      ),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(28),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                children: [
                  Icon(
                    Icons.mark_email_unread_outlined,
                    size: 90,
                    color: Theme.of(context).colorScheme.primary,
                  ),
                  const SizedBox(height: 24),
                  Text(
                    'Verifica tu correo electrónico',
                    textAlign: TextAlign.center,
                    style: Theme.of(context).textTheme.headlineSmall,
                  ),
                  const SizedBox(height: 16),
                  const Text(
                    'Envía el correo de verificación y abre '
                    'el enlace que recibirás para activar tu cuenta.',
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),

                  FilledButton(
                    onPressed: _loading
                        ? null
                        : () => _execute(() async {
                            await repository.sendVerificationEmail();
                            _message('Correo enviado.');
                          }),
                    child: const Text('Enviar correo de verificación'),
                  ),

                  const SizedBox(height: 12),

                  OutlinedButton(
                    onPressed: _loading
                        ? null
                        : () => _execute(() async {
                            final verified = await repository.reloadUser();

                            if (!verified) {
                              _message('Tu correo aún no está verificado.');
                            }
                          }),
                    child: const Text('Ya verifiqué mi correo'),
                  ),

                  const SizedBox(height: 12),

                  TextButton(
                    onPressed: _loading
                        ? null
                        : () => _execute(repository.signOut),
                    child: const Text('Cerrar sesión'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
