
import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/sesion_usuario.dart';
import '../widgets/paw_ui.dart';
import 'home_screen.dart';

class LoginScreen extends StatefulWidget {
  const LoginScreen({super.key});

  @override
  State<LoginScreen> createState() => _LoginScreenState();
}

class _LoginScreenState extends State<LoginScreen> {
  final _formKey = GlobalKey<FormState>();
  final _nombreCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  bool _esRegistro = false;
  bool _cargando = false;
  bool _ocultarPass = true;

  Future<void> _enviar() async {
    if (!_formKey.currentState!.validate()) return;

    final email = _emailCtrl.text.trim();
    final pass = _passCtrl.text.trim();
    final nombre = _nombreCtrl.text.trim();

    setState(() => _cargando = true);

    try {
      if (_esRegistro) {
        final registrado = await ApiService.registrarUsuario(nombre, email, pass);
        if (!mounted) return;
        if (registrado) {
          setState(() => _esRegistro = false);
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(
              content: Text('Cuenta creada. Ahora inicia sesión'),
              backgroundColor: Color(0xFF0B6E5C),
            ),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('No se pudo registrar (verifica si el correo ya existe)')),
          );
        }
      } else {
        final usuario = await ApiService.login(email, pass);
        if (!mounted) return;
        if (usuario != null) {
          SesionUsuario.iniciarSesion(
            id: usuario['id'],
            nombre: usuario['nombre'],
            email: usuario['email'],
            rol: usuario['rol'] ?? 'cliente',
          );
          Navigator.pushReplacement(
            context,
            MaterialPageRoute(builder: (_) => const HomeScreen()),
          );
        } else {
          ScaffoldMessenger.of(context).showSnackBar(
            const SnackBar(content: Text('Correo o contraseña incorrectos')),
          );
        }
      }
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Ocurrió un error al conectar con el servidor'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(20),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 420),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  TarjetaClinica(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const EstadoBadge(
                          texto: 'Portal de Tutores',
                          icono: Icons.pets,
                        ),
                        const SizedBox(height: 8),
                        Text(
                          _esRegistro ? 'Crear Cuenta de Tutor' : '¡Hola de nuevo, tutor!',
                          style: const TextStyle(
                            fontSize: 24,
                            fontWeight: FontWeight.bold,
                            color: Color(0xFF0F172A),
                          ),
                        ),
                        const SizedBox(height: 4),
                        const Text(
                          'El bienestar de tus mejores amigos en un solo lugar.',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 14),
                  TarjetaClinica(
                    padding: const EdgeInsets.all(20),
                    child: Form(
                      key: _formKey,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          if (_esRegistro) ...[
                            TextFormField(
                              controller: _nombreCtrl,
                              decoration: const InputDecoration(
                                labelText: 'Nombre Completo',
                                prefixIcon: Icon(Icons.person_outline),
                              ),
                              validator: (v) => (_esRegistro && (v == null || v.trim().isEmpty))
                                  ? 'Ingresa tu nombre'
                                  : null,
                            ),
                            const SizedBox(height: 14),
                          ],
                          TextFormField(
                            controller: _emailCtrl,
                            keyboardType: TextInputType.emailAddress,
                            decoration: const InputDecoration(
                              labelText: 'Correo del tutor',
                              prefixIcon: Icon(Icons.mail_outline),
                            ),
                            validator: (v) {
                              if (v == null || v.trim().isEmpty) {
                                return 'Ingresa tu correo';
                              }

                              if (!RegExp(r'^[^@\s]+@[^@\s]+\.[^@\s]+$').hasMatch(v.trim())) {
                                return 'Ingresa un correo válido';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 14),
                          TextFormField(
                            controller: _passCtrl,
                            obscureText: _ocultarPass,
                            decoration: InputDecoration(
                              labelText: 'Contraseña',
                              prefixIcon: const Icon(Icons.key_outlined),
                              suffixIcon: IconButton(
                                icon: Icon(_ocultarPass ? Icons.visibility_off : Icons.visibility),
                                onPressed: () => setState(() => _ocultarPass = !_ocultarPass),
                              ),
                            ),
                            validator: (v) {
                              if (v == null || v.isEmpty) {
                                return 'Ingresa tu contraseña';
                              }

                              if (_esRegistro && v.length < 8) {
                                return 'La contraseña debe tener mínimo 8 caracteres';
                              }

                              return null;
                            },
                          ),
                          const SizedBox(height: 20),
                          SizedBox(
                            height: 50,
                            child: ElevatedButton(
                              onPressed: _cargando ? null : _enviar,
                              style: ElevatedButton.styleFrom(
                                backgroundColor: primaryColor,
                                foregroundColor: Colors.white,
                              ),
                              child: _cargando
                                  ? const CircularProgressIndicator(color: Colors.white)
                                  : Text(
                                      _esRegistro ? 'Crear mi cuenta →' : 'Ingresar a Paw Portal →',
                                      style: const TextStyle(fontSize: 16, fontWeight: FontWeight.bold),
                                    ),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  TarjetaClinica(
                    color: const Color(0xFFE0F2FE),
                    padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFF0284C7),
                        child: Icon(Icons.pets, color: Colors.white, size: 18),
                      ),
                      title: Text(
                        _esRegistro ? '¿Ya tienes cuenta?' : '¿Primera vez en Paw Portal?',
                        style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 13),
                      ),
                      subtitle: Text(
                        _esRegistro ? 'Accede a tus mascotas' : 'Regístrate y agenda tu cita',
                        style: const TextStyle(fontSize: 11),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => setState(() => _esRegistro = !_esRegistro),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF0369A1),
                          foregroundColor: Colors.white,
                        ),
                        child: Text(
                          _esRegistro ? 'Entrar' : 'Registrar',
                          style: const TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ),
                    ),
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
