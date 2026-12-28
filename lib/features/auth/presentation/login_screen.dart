import 'package:material_ui/material_ui.dart';

import '../../../core/theme.dart';
import '../data/auth_repository.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key, required this.onLogin});

  /// Aquí se conectará la llamada a POST /auth/login de NestJS.
  final Future<void> Function(String user, String password) onLogin;

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _user = TextEditingController();
  final _password = TextEditingController();
  bool _hidden = true;
  bool _loading = false;
  String? _error;

  @override
  void dispose() {
    _user.dispose();
    _password.dispose();
    super.dispose();
  }

  Future<void> _submit() async {
    if (_loading || !_formKey.currentState!.validate()) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _loading = true;
      _error = null;
    });
    try {
      await widget.onLogin(_user.text.trim(), _password.text);
    } on AuthException catch (e) {
      if (mounted) setState(() => _error = e.message);
    } catch (_) {
      if (mounted) setState(() => _error = 'No se pudo iniciar sesión.');
    } finally {
      if (mounted) setState(() => _loading = false);
    }
  }

  Widget _label(String text) => Padding(
        padding: const EdgeInsets.only(bottom: 8),
        child: Align(
          alignment: Alignment.centerLeft,
          child: Text(text,
              style: const TextStyle(fontSize: 14, fontWeight: FontWeight.w600)),
        ),
      );

  @override
  Widget build(BuildContext context) {
    const muted =
        TextStyle(fontSize: 14, height: 1.4, color: AppColors.textMuted);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.symmetric(horizontal: 21, vertical: 24),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: AutofillGroup(
                child: Form(
                  key: _formKey,
                  child: Column(
                    children: [
                      Image.asset('assets/images/logo_centro_expositor.png',
                          width: 110, semanticLabel: 'Centro Expositor Puebla'),
                      const SizedBox(height: 28),
                      const Text('PORTAL DE DOCUMENTOS',
                          style: TextStyle(
                              fontSize: 12,
                              fontWeight: FontWeight.w700,
                              color: AppColors.primary)),
                      const SizedBox(height: 14),
                      const Text('Inicia sesión',
                          style: TextStyle(
                              fontSize: 32, fontWeight: FontWeight.w700)),
                      const SizedBox(height: 12),
                      const Text(
                        'Accede con tu cuenta institucional para generar y consultar documentos.',
                        textAlign: TextAlign.center,
                        style: muted,
                      ),
                      const SizedBox(height: 22),
                      _label('Correo electrónico'),
                      TextFormField(
                        controller: _user,
                        keyboardType: TextInputType.emailAddress,
                        textInputAction: TextInputAction.next,
                        autocorrect: false,
                        autofillHints: const [AutofillHints.username],
                        style: const TextStyle(fontSize: 14),
                        validator: (v) => (v == null || !v.contains('@'))
                            ? 'Escribe tu correo'
                            : null,
                      ),
                      const SizedBox(height: 16),
                      _label('Contraseña'),
                      TextFormField(
                        controller: _password,
                        obscureText: _hidden,
                        maxLength: 128,
                        buildCounter: (context,
                                {required currentLength,
                                required isFocused,
                                required maxLength}) =>
                            null,
                        autofillHints: const [AutofillHints.password],
                        onFieldSubmitted: (_) => _submit(),
                        style: const TextStyle(fontSize: 14),
                        decoration: InputDecoration(
                          suffixIcon: IconButton(
                            tooltip: _hidden
                                ? 'Mostrar contraseña'
                                : 'Ocultar contraseña',
                            icon: Icon(_hidden
                                ? Icons.visibility_outlined
                                : Icons.visibility_off_outlined),
                            onPressed: () => setState(() => _hidden = !_hidden),
                          ),
                        ),
                        validator: (v) => (v == null || v.isEmpty)
                            ? 'Escribe tu contraseña'
                            : null,
                      ),
                      if (_error != null) ...[
                        const SizedBox(height: 12),
                        Text(_error!,
                            style: const TextStyle(color: AppColors.error)),
                      ],
                      const SizedBox(height: 16),
                      FilledButton(
                        onPressed: _loading ? null : _submit,
                        child: _loading
                            ? const SizedBox.square(
                                dimension: 20,
                                child:
                                    CircularProgressIndicator(strokeWidth: 2),
                              )
                            : const Text('Iniciar sesión'),
                      ),
                      const SizedBox(height: 18),
                      const Text('¿No puedes acceder?',
                          style: TextStyle(
                              fontWeight: FontWeight.w600,
                              color: AppColors.textMuted)),
                      const SizedBox(height: 4),
                      const Text('Contacta con soporte interno.', style: muted),
                      const SizedBox(height: 16),
                      const Divider(),
                      const SizedBox(height: 8),
                      const Text('Centro Expositor Puebla', style: muted),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
