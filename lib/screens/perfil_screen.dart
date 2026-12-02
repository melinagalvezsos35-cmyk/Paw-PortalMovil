import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../utils/sesion_usuario.dart';
import '../utils/tips_favoritos.dart';
import '../widgets/paw_header.dart';
import '../widgets/paw_ui.dart';
import 'login_screen.dart';

class PerfilScreen extends StatefulWidget {
  const PerfilScreen({super.key});

  @override
  State<PerfilScreen> createState() => _PerfilScreenState();
}

class _PerfilScreenState extends State<PerfilScreen> {
  void _abrirModalEditarPerfil() {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController(text: SesionUsuario.nombre ?? '');
    final emailCtrl = TextEditingController(text: SesionUsuario.email ?? '');
    final telPrincipalCtrl =
        TextEditingController(text: SesionUsuario.telefono ?? '');
    final telSecundarioCtrl =
        TextEditingController(text: SesionUsuario.telefonoSecundario ?? '');

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 20,
          bottom: MediaQuery.of(ctx).viewInsets.bottom + 24,
        ),
        child: Form(
          key: formKey,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                const Text(
                  'Editar Mis Datos',
                  style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                ),
                const SizedBox(height: 14),
                TextFormField(
                  controller: nombreCtrl,
                  decoration: const InputDecoration(
                    labelText: 'Nombre completo *',
                    prefixIcon: Icon(Icons.person_outline),
                  ),
                  validator: (v) => (v == null || v.trim().isEmpty)
                      ? 'Ingresa tu nombre'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: emailCtrl,
                  keyboardType: TextInputType.emailAddress,
                  decoration: const InputDecoration(
                    labelText: 'Correo electrónico *',
                    prefixIcon: Icon(Icons.email_outlined),
                  ),
                  validator: (v) => (v == null || !v.contains('@'))
                      ? 'Ingresa un correo válido'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: telPrincipalCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Teléfono principal *',
                    hintText: 'Ej. 9981234567',
                    prefixIcon: Icon(Icons.phone_outlined),
                  ),
                  validator: (v) => (v == null || v.trim().length < 8)
                      ? 'Ingresa un teléfono válido'
                      : null,
                ),
                const SizedBox(height: 12),
                TextFormField(
                  controller: telSecundarioCtrl,
                  keyboardType: TextInputType.phone,
                  inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                  decoration: const InputDecoration(
                    labelText: 'Otro teléfono de contacto (opcional)',
                    hintText: 'Ej. Familiar o emergencia',
                    prefixIcon: Icon(Icons.contact_phone_outlined),
                  ),
                ),
                const SizedBox(height: 18),
                SizedBox(
                  height: 48,
                  child: ElevatedButton(
                    onPressed: () {
                      if (!formKey.currentState!.validate()) return;
                      setState(() {
                        SesionUsuario.actualizarPerfil(
                          nombreUsuario: nombreCtrl.text,
                          emailUsuario: emailCtrl.text,
                          telefonoUsuario: telPrincipalCtrl.text,
                          telefonoSecundarioUsuario: telSecundarioCtrl.text,
                        );
                      });
                      Navigator.pop(ctx);
                      ScaffoldMessenger.of(context).showSnackBar(
                        const SnackBar(
                          content: Text('Datos actualizados correctamente'),
                          backgroundColor: Color(0xFF0B6E5C),
                        ),
                      );
                    },
                    child: const Text(
                      'Guardar Cambios',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  void _mostrarDetalleTip(TipWellness tip) {
    const primaryColor = Color(0xFF0B6E5C);
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => Padding(
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(16),
              child: Image.network(
                tip.imagenUrl,
                height: 170,
                width: double.infinity,
                fit: BoxFit.cover,
                errorBuilder: (_, __, ___) => Container(
                  height: 120,
                  color: const Color(0xFFDFF5EF),
                  child: const Center(
                    child: Icon(Icons.pets, size: 42, color: primaryColor),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: const Color(0xFFDFF5EF),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Text(
                tip.etiqueta,
                style: const TextStyle(
                  fontSize: 11,
                  fontWeight: FontWeight.bold,
                  color: primaryColor,
                ),
              ),
            ),
            const SizedBox(height: 8),
            Text(
              tip.titulo,
              style: const TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: Color(0xFF0F172A),
              ),
            ),
            const SizedBox(height: 4),
            Text(
              tip.autor,
              style: const TextStyle(fontSize: 12, color: Colors.black54),
            ),
            const SizedBox(height: 12),
            Text(
              tip.descripcion,
              style: const TextStyle(
                fontSize: 14,
                height: 1.45,
                color: Color(0xFF334155),
              ),
            ),
            const SizedBox(height: 18),
            SizedBox(
              width: double.infinity,
              child: OutlinedButton.icon(
                onPressed: () {
                  TipsManager.alternarFavorito(tip);
                  Navigator.pop(ctx);
                },
                icon: const Icon(Icons.bookmark_remove_outlined),
                label: const Text('Quitar de Favoritos'),
                style: OutlinedButton.styleFrom(
                  foregroundColor: Colors.red,
                  side: const BorderSide(color: Colors.red),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);
    final nombre = SesionUsuario.nombre ?? 'Usuario';
    final email = SesionUsuario.email ?? 'correo@ejemplo.com';
    final telefono = SesionUsuario.telefono ?? '';
    final telefonoSec = SesionUsuario.telefonoSecundario ?? '';
    final inicial = nombre.isNotEmpty ? nombre[0].toUpperCase() : 'U';

    return Scaffold(
      appBar: const PawHeader(
        subtitulo: 'PAW PORTAL PARENTS',
        titulo: 'Mi Perfil',
      ),
      body: ListView(
        padding: const EdgeInsets.all(16),
        children: [
          TarjetaClinica(
            padding: const EdgeInsets.symmetric(vertical: 24, horizontal: 20),
            child: Column(
              children: [
                CircleAvatar(
                  radius: 38,
                  backgroundColor: const Color(0xFFDFF5EF),
                  child: Text(
                    inicial,
                    style: const TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.bold,
                      color: primaryColor,
                    ),
                  ),
                ),
                const SizedBox(height: 14),
                Text(
                  nombre,
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  email,
                  style: const TextStyle(fontSize: 14, color: Colors.black54),
                ),
                const SizedBox(height: 6),
                Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const Icon(
                      Icons.phone_outlined,
                      size: 15,
                      color: primaryColor,
                    ),
                    const SizedBox(width: 5),
                    Text(
                      telefono.isNotEmpty
                          ? telefono
                          : 'Sin teléfono registrado',
                      style: const TextStyle(
                        fontSize: 14,
                        fontWeight: FontWeight.w600,
                        color: Color(0xFF334155),
                      ),
                    ),
                  ],
                ),
                if (telefonoSec.isNotEmpty) ...[
                  const SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(
                        Icons.contact_phone_outlined,
                        size: 14,
                        color: Colors.black45,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        'Contacto alt: $telefonoSec',
                        style: const TextStyle(
                          fontSize: 13,
                          color: Colors.black54,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 12),
                const EstadoBadge(
                  texto: 'Cuenta Cliente • Activa',
                  fondo: Color(0xFFDFF5EF),
                  textoColor: primaryColor,
                  icono: Icons.verified_user,
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    onPressed: _abrirModalEditarPerfil,
                    icon: const Icon(Icons.edit_outlined, size: 18),
                    label: const Text('Editar Datos'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: primaryColor,
                      side: const BorderSide(color: primaryColor),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          ValueListenableBuilder<List<TipWellness>>(
            valueListenable: TipsManager.favoritos,
            builder: (context, favoritos, _) {
              return TarjetaClinica(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(
                        Icons.bookmark,
                        color: primaryColor,
                      ),
                      title: const Text(
                        'Mis Tips Favoritos',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      trailing: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: const Color(0xFFDFF5EF),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Text(
                          '${favoritos.length}',
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            color: primaryColor,
                          ),
                        ),
                      ),
                    ),
                    if (favoritos.isEmpty)
                      const Padding(
                        padding: EdgeInsets.only(bottom: 8),
                        child: Text(
                          'Aún no has guardado tips de bienestar. Márcalos con el ícono de guardar en Inicio.',
                          style: TextStyle(fontSize: 13, color: Colors.black54),
                        ),
                      )
                    else
                      ...favoritos.map(
                        (tip) => Container(
                          margin: const EdgeInsets.only(bottom: 10),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF4F7F6),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: ListTile(
                            onTap: () => _mostrarDetalleTip(tip),
                            leading: ClipRRect(
                              borderRadius: BorderRadius.circular(10),
                              child: Image.network(
                                tip.imagenUrl,
                                width: 48,
                                height: 48,
                                fit: BoxFit.cover,
                                errorBuilder: (_, __, ___) => const CircleAvatar(
                                  backgroundColor: Color(0xFFDFF5EF),
                                  child: Icon(Icons.pets, color: primaryColor),
                                ),
                              ),
                            ),
                            title: Text(
                              tip.titulo,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            subtitle: Text(
                              tip.etiqueta,
                              style: const TextStyle(
                                fontSize: 11,
                                color: primaryColor,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                            trailing: IconButton(
                              tooltip: 'Quitar de favoritos',
                              icon: const Icon(
                                Icons.bookmark_remove_outlined,
                                color: Colors.red,
                                size: 20,
                              ),
                              onPressed: () =>
                                  TipsManager.alternarFavorito(tip),
                            ),
                          ),
                        ),
                      ),
                    const Divider(),
                    ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const Icon(Icons.logout, color: Colors.red),
                      title: const Text(
                        'Cerrar Sesión',
                        style: TextStyle(
                          color: Colors.red,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      onTap: () {
                        SesionUsuario.cerrarSesion();
                        Navigator.pushAndRemoveUntil(
                          context,
                          MaterialPageRoute(
                            builder: (_) => const LoginScreen(),
                          ),
                          (_) => false,
                        );
                      },
                    ),
                  ],
                ),
              );
            },
          ),
        ],
      ),
    );
  }
}