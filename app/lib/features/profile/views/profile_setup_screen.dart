import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../auth/repositories/auth_repository.dart';
import '../repositories/profile_repository.dart';

class ProfileSetupScreen extends ConsumerStatefulWidget {
  const ProfileSetupScreen({super.key});

  @override
  ConsumerState<ProfileSetupScreen> createState() => _ProfileSetupScreenState();
}

class _ProfileSetupScreenState extends ConsumerState<ProfileSetupScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nameController = TextEditingController();

  bool _loading = false;

  @override
  void dispose() {
    _nameController.dispose();
    super.dispose();
  }

  Future<void> _saveProfile() async {
    if (_loading || !_formKey.currentState!.validate()) {
      return;
    }

    final user = ref.read(authRepositoryProvider).currentUser;

    if (user == null || user.email == null || !user.emailVerified) {
      return;
    }

    setState(() => _loading = true);

    try {
      await ref
          .read(profileRepositoryProvider)
          .createProfile(
            uid: user.uid,
            name: _nameController.text,
            email: user.email!,
          );
    } catch (error) {
      debugPrint('Error creando perfil: $error');

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo guardar tu perfil. Intenta nuevamente.'),
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _loading = false);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final user = ref.read(authRepositoryProvider).currentUser;

    return SafeArea(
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
                    Icons.person_outline_rounded,
                    size: 90,
                    color: theme.colorScheme.primary,
                  ),

                  const SizedBox(height: 24),

                  Text(
                    'Configuremos tu perfil',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.headlineSmall?.copyWith(
                      fontWeight: FontWeight.bold,
                    ),
                  ),

                  const SizedBox(height: 12),

                  Text(
                    'Personaliza tu experiencia y comienza '
                    'a tomar el control de tus finanzas.',
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodyLarge,
                  ),

                  const SizedBox(height: 32),

                  TextFormField(
                    controller: _nameController,
                    enabled: !_loading,
                    textCapitalization: TextCapitalization.words,
                    textInputAction: TextInputAction.done,
                    maxLength: 80,
                    decoration: const InputDecoration(
                      labelText: 'Nombre completo',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (value) {
                      final name = value?.trim() ?? '';

                      if (name.length < 2) {
                        return 'Ingresa tu nombre completo.';
                      }

                      if (name.length > 80) {
                        return 'El nombre es demasiado largo.';
                      }

                      return null;
                    },
                  ),

                  const SizedBox(height: 16),

                  InputDecorator(
                    decoration: const InputDecoration(
                      labelText: 'Correo electrónico',
                      prefixIcon: Icon(Icons.email_outlined),
                    ),
                    child: Text(user?.email ?? ''),
                  ),

                  const SizedBox(height: 16),

                  const InputDecorator(
                    decoration: InputDecoration(
                      labelText: 'Moneda principal',
                      prefixIcon: Icon(Icons.payments_outlined),
                    ),
                    child: Text('Lempira hondureño (HNL)'),
                  ),

                  const SizedBox(height: 32),

                  FilledButton(
                    onPressed: _loading ? null : _saveProfile,
                    child: _loading
                        ? const SizedBox(
                            width: 24,
                            height: 24,
                            child: CircularProgressIndicator(strokeWidth: 2),
                          )
                        : const Text('Completar perfil'),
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
