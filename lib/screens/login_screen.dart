
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../services/api_service.dart';
import '../utils/sesion_usuario.dart';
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
  final _telefonoCtrl = TextEditingController();
  final _passwordCtrl = TextEditingController();

  bool _esRegistro = false;
  bool _ocultarPassword = true;
  bool _cargando = false;

  @override
  void dispose() {
    _nombreCtrl.dispose();
    _emailCtrl.dispose();
    _telefonoCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  Future<void> _enviarFormulario() async {
    if (!_formKey.currentState!.validate()) return;
    setState(() => _cargando = true);

    try {
      final email = _emailCtrl.text.trim();
      final password = _passwordCtrl.text.trim();
      final telefono = _telefonoCtrl.text.trim();

      if (_esRegistro) {
        final nombre = _nombreCtrl.text.trim();
        final ok = await ApiService.registrarUsuario(
          nombre,
          email,
          password,
        );

        if (!mounted) return;

        if (ok) {
          final resLogin = await ApiService.login(email, password);
          if (!mounted) return;

          final user = resLogin?['usuario'] ?? resLogin;
          final idReal = int.tryParse((user?['id'] ?? '').toString());

          if (idReal != null) {
            SesionUsuario.iniciarSesion(
              idUsuario: idReal,
              nombreUsuario: (user?['nombre'] ?? nombre).toString(),
              emailUsuario: (user?['email'] ?? email).toString(),
              telefonoUsuario: telefono,
            );
            _irAlInicio();
          } else {
            _mostrarError(
              'Cuenta creada, pero no se pudo obtener el ID del usuario',
            );
          }
        } else {
          _mostrarError('No se pudo completar el registro');
        }
      } else {
        final res = await ApiService.login(email, password);

        if (!mounted) return;

        if (res != null && res['error'] == null) {
          final user = res['usuario'] ?? res;
          final idReal = int.tryParse((user['id'] ?? '').toString());
          final telBackend =
              (user['telefono'] ?? user['telefono_principal'] ?? '').toString();

          if (idReal != null) {
            SesionUsuario.iniciarSesion(
              idUsuario: idReal,
              nombreUsuario:
                  (user['nombre'] ?? email.split('@').first).toString(),
              emailUsuario: (user['email'] ?? email).toString(),
              telefonoUsuario: telefono.isNotEmpty ? telefono : telBackend,
            );
            _irAlInicio();
          } else {
            _mostrarError('No se pudo identificar el usuario');
          }
        } else {
          _mostrarError(
            res?['error']?.toString() ?? 'Correo o contraseña incorrectos',
          );
        }
      }
    } catch (e) {
      if (mounted) _mostrarError('Error de conexión con el servidor');
    } finally {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _irAlInicio() {
    Navigator.pushReplacement(
      context,
      MaterialPageRoute(builder: (_) => const HomeScreen()),
    );
  }

  void _mostrarError(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(content: Text(mensaje), backgroundColor: Colors.red),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);

    return Scaffold(
      backgroundColor: const Color(0xFFF4F7F6),
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Card(
              elevation: 0,
              color: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(24),
              ),
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Form(
                  key: _formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      const CircleAvatar(
                        radius: 34,
                        backgroundColor: Color(0xFFDFF5EF),
                        child: Icon(Icons.pets, size: 34, color: primaryColor),
                      ),
                      const SizedBox(height: 14),
                      Text(
                        _esRegistro ? 'Crear Cuenta' : 'Bienvenido a Paw Portal',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF0F172A),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        _esRegistro
                            ? 'Registra tus datos para gestionar tus mascotas'
                            : 'Ingresa tus datos para continuar',
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                      const SizedBox(height: 22),
                      if (_esRegistro) ...[
                        TextFormField(
                          controller: _nombreCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nombre completo *',
                            prefixIcon: Icon(Icons.person_outline),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Ingresa tu nombre'
                              : null,
                        ),
                        const SizedBox(height: 12),
                      ],
                      TextFormField(
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                        decoration: const InputDecoration(
                          labelText: 'Correo electrónico *',
                          prefixIcon: Icon(Icons.email_outlined),
                        ),
                        validator: (v) {
                          final correo = v?.trim() ?? '';

                          final expresion = RegExp(
                            r'^[A-Za-z0-9.!#$%&*+/=?^_`{|}~-]+@[A-Za-z0-9-]+(\.[A-Za-z0-9-]+)+$',
                          );

                          if (correo.isEmpty) {
                            return 'Ingresa tu correo electrónico';
                          }

                          if (!expresion.hasMatch(correo)) {
                            return 'Ingresa un correo electrónico válido';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _telefonoCtrl,
                        keyboardType: TextInputType.phone,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(10),
                        ],
                        decoration: const InputDecoration(
                          labelText: 'Número de teléfono *',
                          hintText: 'Ej. 9981234567',
                          prefixIcon: Icon(Icons.phone_outlined),
                        ),
                        validator: (v) {
                          if (v == null ||
                              !RegExp(r'^\d{10}$').hasMatch(v.trim())) {
                            return 'El teléfono debe tener exactamente 10 dígitos';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 12),
                      TextFormField(
                        controller: _passwordCtrl,
                        obscureText: _ocultarPassword,
                        decoration: InputDecoration(
                          labelText: 'Contraseña *',
                          prefixIcon: const Icon(Icons.lock_outline),
                          suffixIcon: IconButton(
                            onPressed: () => setState(
                              () => _ocultarPassword = !_ocultarPassword,
                            ),
                            icon: Icon(
                              _ocultarPassword
                                  ? Icons.visibility_off_outlined
                                  : Icons.visibility_outlined,
                            ),
                          ),
                        ),
                        validator: (v) {
                          if (v == null || v.length < 8) {
                            return 'La contraseña debe tener mínimo 8 caracteres';
                          }

                          return null;
                        },
                      ),
                      const SizedBox(height: 20),
                      SizedBox(
                        height: 48,
                        child: ElevatedButton(
                          onPressed: _cargando ? null : _enviarFormulario,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: primaryColor,
                            foregroundColor: Colors.white,
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(14),
                            ),
                          ),
                          child: _cargando
                              ? const SizedBox(
                                  width: 22,
                                  height: 22,
                                  child: CircularProgressIndicator(
                                    strokeWidth: 2,
                                    color: Colors.white,
                                  ),
                                )
                              : Text(
                                  _esRegistro
                                      ? 'Registrarme'
                                      : 'Iniciar Sesión',
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    fontSize: 15,
                                  ),
                                ),
                        ),
                      ),
                      const SizedBox(height: 12),
                      TextButton(
                        onPressed: () =>
                            setState(() => _esRegistro = !_esRegistro),
                        child: Text(
                          _esRegistro
                              ? '¿Ya tienes cuenta? Inicia sesión'
                              : '¿No tienes cuenta? Regístrate aquí',
                          style: const TextStyle(color: primaryColor),
                        ),
                      ),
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
