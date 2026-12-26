import 'package:flutter/material.dart';
import '../../theme/app_spacing.dart';
import '../../widgets/app_snackbar.dart';
import '../services/auth_service.dart';

/// Registro inicial: la app es offline y de un solo usuario,
/// así que solo se pide el nombre (apellido opcional).
class RegisterScreen extends StatefulWidget {
  final AuthService authService;
  final VoidCallback onRegisterComplete;

  const RegisterScreen({
    super.key,
    required this.authService,
    required this.onRegisterComplete,
  });

  @override
  State<RegisterScreen> createState() => _RegisterScreenState();
}

class _RegisterScreenState extends State<RegisterScreen> {
  final _formKey = GlobalKey<FormState>();
  final _firstNameController = TextEditingController();
  final _lastNameController = TextEditingController();
  bool _isLoading = false;

  @override
  void dispose() {
    _firstNameController.dispose();
    _lastNameController.dispose();
    super.dispose();
  }

  Future<void> _handleRegister() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);
    try {
      await widget.authService.registerUser(
        firstName: _firstNameController.text.trim(),
        lastName: _lastNameController.text.trim(),
      );
      if (mounted) widget.onRegisterComplete();
    } catch (e) {
      debugPrint('Error al registrar usuario: $e');
      if (mounted) AppSnackBar.error(context, 'No se pudo guardar tu nombre');
    } finally {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return Scaffold(
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(AppSpacing.xl),
          child: Form(
            key: _formKey,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const SizedBox(height: AppSpacing.xxl * 2),
                Icon(
                  Icons.fitness_center,
                  size: 64,
                  color: theme.colorScheme.secondary,
                ),
                const SizedBox(height: AppSpacing.xl),
                Text(
                  'Bienvenido a LC Gym',
                  style: theme.textTheme.headlineMedium
                      ?.copyWith(fontWeight: FontWeight.bold),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.s),
                Text(
                  '¿Cómo te llamas?',
                  style: theme.textTheme.bodyLarge
                      ?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: AppSpacing.xxl),
                TextFormField(
                  controller: _firstNameController,
                  decoration: const InputDecoration(
                    labelText: 'Nombre',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  textCapitalization: TextCapitalization.words,
                  textInputAction: TextInputAction.next,
                  validator: (value) => value == null || value.trim().isEmpty
                      ? 'El nombre es requerido'
                      : null,
                ),
                const SizedBox(height: AppSpacing.l),
                TextFormField(
                  controller: _lastNameController,
                  decoration: const InputDecoration(
                    labelText: 'Apellido (opcional)',
                    prefixIcon: Icon(Icons.badge_outlined),
                  ),
                  textCapitalization: TextCapitalization.words,
                  onFieldSubmitted: (_) => _handleRegister(),
                ),
                const SizedBox(height: AppSpacing.xxl),
                FilledButton(
                  onPressed: _isLoading ? null : _handleRegister,
                  child: _isLoading
                      ? const SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        )
                      : const Text('Comenzar'),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
