import 'package:flutter/material.dart';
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
  bool _recordatoriosActivos = true;

  void _confirmarCerrarSesion() {
    showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
        title: const Text('Cerrar sesión'),
        content: const Text('¿Seguro que deseas salir de tu cuenta de tutor?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: const Color(0xFFB91C1C),
              foregroundColor: Colors.white,
            ),
            onPressed: () {
              Navigator.pop(ctx);
              SesionUsuario.cerrarSesion();
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (_) => const LoginScreen()),
                (route) => false,
              );
            },
            child: const Text('Salir'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);

    final nombreRaw = SesionUsuario.nombre ?? '';
    final correoRaw = SesionUsuario.email ?? '';
    final rolRaw = SesionUsuario.rol ?? 'cliente';

    final nombreMostrar = nombreRaw.isNotEmpty ? nombreRaw : 'Tutor Paw Portal';
    final correoMostrar = correoRaw.isNotEmpty ? correoRaw : 'Sin correo registrado';
    final rolMostrar = rolRaw.isNotEmpty
        ? rolRaw[0].toUpperCase() + rolRaw.substring(1)
        : 'Cliente';

    return Scaffold(
      appBar: const PawHeader(
        subtitulo: 'PAW PORTAL PARENTS',
        titulo: 'Mi Perfil',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          children: [
            TarjetaClinica(
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  CircleAvatar(
                    radius: 36,
                    backgroundColor: const Color(0xFFDFF5EF),
                    child: Text(
                      nombreMostrar[0].toUpperCase(),
                      style: const TextStyle(
                        fontSize: 28,
                        fontWeight: FontWeight.bold,
                        color: primaryColor,
                      ),
                    ),
                  ),
                  const SizedBox(height: 12),
                  Text(
                    nombreMostrar,
                    style: const TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                      color: Color(0xFF0F172A),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    correoMostrar,
                    style: const TextStyle(fontSize: 13, color: Colors.black54),
                  ),
                  const SizedBox(height: 10),
                  EstadoBadge(
                    texto: 'Cuenta $rolMostrar • Activa',
                    icono: Icons.verified_user,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Sección de Tips Favoritos guardados desde Inicio
            ValueListenableBuilder<List<TipWellness>>(
              valueListenable: TipsManager.favoritos,
              builder: (context, favoritos, _) {
                return TarjetaClinica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          const Row(
                            children: [
                              Icon(Icons.bookmark_rounded, color: primaryColor, size: 20),
                              SizedBox(width: 8),
                              Text(
                                'Mis Tips Favoritos',
                                style: TextStyle(
                                  fontSize: 16,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ],
                          ),
                          EstadoBadge(texto: '${favoritos.length}'),
                        ],
                      ),
                      const SizedBox(height: 10),
                      if (favoritos.isEmpty)
                        const Text(
                          'Aún no has guardado consejos. Toca "Guardar tip" en Inicio para verlos aquí.',
                          style: TextStyle(fontSize: 12.5, color: Colors.black54),
                        )
                      else
                        ...favoritos.map(
                          (tip) => Padding(
                            padding: const EdgeInsets.only(bottom: 8),
                            child: Container(
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFF5F8F7),
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Row(
                                children: [
                                  ClipRRect(
                                    borderRadius: BorderRadius.circular(8),
                                    child: Image.network(
                                      tip.imagenUrl,
                                      width: 54,
                                      height: 54,
                                      fit: BoxFit.cover,
                                      errorBuilder: (_, __, ___) => Container(
                                        width: 54,
                                        height: 54,
                                        color: const Color(0xFFDFF5EF),
                                        child: const Icon(Icons.pets, color: primaryColor),
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: Column(
                                      crossAxisAlignment: CrossAxisAlignment.start,
                                      children: [
                                        Text(
                                          tip.etiqueta,
                                          style: const TextStyle(
                                            fontSize: 10,
                                            fontWeight: FontWeight.bold,
                                            color: primaryColor,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          tip.titulo,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const SizedBox(height: 2),
                                        Text(
                                          tip.descripcion,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style: const TextStyle(
                                            fontSize: 11.5,
                                            color: Colors.black54,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                  IconButton(
                                    tooltip: 'Quitar de favoritos',
                                    onPressed: () {
                                      TipsManager.alternarFavorito(tip);
                                      ScaffoldMessenger.of(context).showSnackBar(
                                        const SnackBar(
                                          content: Text('Tip eliminado de favoritos'),
                                          backgroundColor: primaryColor,
                                        ),
                                      );
                                    },
                                    icon: const Icon(
                                      Icons.delete_outline,
                                      color: Colors.redAccent,
                                      size: 20,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                );
              },
            ),
            const SizedBox(height: 16),

            TarjetaClinica(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              child: Column(
                children: [
                  SwitchListTile(
                    activeThumbColor: primaryColor,
                    secondary: const CircleAvatar(
                      backgroundColor: Color(0xFFDFF5EF),
                      child: Icon(Icons.notifications_active_outlined, color: primaryColor),
                    ),
                    title: const Text(
                      'Recordatorios de vacunas',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: const Text(
                      'Avisos preventivos y próximas citas',
                      style: TextStyle(fontSize: 12),
                    ),
                    value: _recordatoriosActivos,
                    onChanged: (val) => setState(() => _recordatoriosActivos = val),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(0xFFDFF5EF),
                      child: Icon(Icons.local_hospital_outlined, color: primaryColor),
                    ),
                    title: Text(
                      'Clínica Veterinaria Paw Portal',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      'Atención integral, consultas y urgencias',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                  const Divider(height: 1),
                  const ListTile(
                    leading: CircleAvatar(
                      backgroundColor: Color(0xFFDFF5EF),
                      child: Icon(Icons.cloud_done_outlined, color: primaryColor),
                    ),
                    title: Text(
                      'Expediente sincronizado',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
                    ),
                    subtitle: Text(
                      'Conectado en tiempo real con recepción',
                      style: TextStyle(fontSize: 12),
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 24),

            SizedBox(
              width: double.infinity,
              height: 48,
              child: OutlinedButton.icon(
                onPressed: _confirmarCerrarSesion,
                style: OutlinedButton.styleFrom(
                  foregroundColor: const Color(0xFFB91C1C),
                  side: const BorderSide(color: Color(0xFFFECACA)),
                  backgroundColor: const Color(0xFFFEF2F2),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(14),
                  ),
                ),
                icon: const Icon(Icons.logout_rounded),
                label: const Text(
                  'Cerrar Sesión',
                  style: TextStyle(fontWeight: FontWeight.bold),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}