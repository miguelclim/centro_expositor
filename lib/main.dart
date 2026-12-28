import 'package:material_ui/material_ui.dart';

import 'core/api/api_client.dart';
import 'core/theme.dart';
import 'features/auth/data/auth_repository.dart';
import 'features/auth/data/usuario.dart';
import 'features/auth/presentation/login_screen.dart';

void main() => runApp(const App());

class App extends StatefulWidget {
  const App({super.key});

  @override
  State<App> createState() => _AppState();
}

class _AppState extends State<App> {
  final _api = ApiClient();
  late final _auth = AuthRepository(_api);
  Usuario? _user;
  bool _starting = true;

  @override
  void initState() {
    super.initState();
    _api.onSessionExpired = () {
      if (mounted) setState(() => _user = null);
    };
    _restore();
  }

  Future<void> _restore() async {
    Usuario? user;
    try {
      user = await _auth.obtenerSesion();
    } finally {
      if (mounted) {
        setState(() {
          _user = user;
          _starting = false;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final user = _user;
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: appTheme,
      home: _starting
          ? const Scaffold(body: Center(child: CircularProgressIndicator()))
          : user == null
              ? LoginScreen(onLogin: (correo, contrasena) async {
                  final u = await _auth.iniciarSesion(correo, contrasena);
                  if (mounted) setState(() => _user = u);
                })
              // Provisional hasta tener la pantalla de inicio
              : Scaffold(
                  body: Center(
                    child: FilledButtonTheme(
                      data: const FilledButtonThemeData(),
                      child: FilledButton(
                        onPressed: () async {
                          await _auth.cerrarSesion();
                          if (mounted) setState(() => _user = null);
                        },
                        child: Text('Hola, ${user.nombre}. Cerrar sesión'),
                      ),
                    ),
                  ),
                ),
    );
  }
}
