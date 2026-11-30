import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/sesion_usuario.dart';
import '../widgets/paw_header.dart';
import '../widgets/paw_ui.dart';
import 'citas_screen.dart';
import 'mascotas_screen.dart';
import 'perfil_screen.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int _indiceActual = 0;

  @override
  Widget build(BuildContext context) {
    final pantallas = [
      _InicioTab(onIrA: (i) => setState(() => _indiceActual = i)),
      const CitasScreen(),
      const MascotasScreen(),
      const PerfilScreen(),
    ];

    return Scaffold(
      body: pantallas[_indiceActual],
      bottomNavigationBar: NavigationBar(
        selectedIndex: _indiceActual,
        onDestinationSelected: (i) => setState(() => _indiceActual = i),
        backgroundColor: Colors.white,
        indicatorColor: const Color(0xFFDFF5EF),
        destinations: const [
          NavigationDestination(
            icon: Icon(Icons.home_outlined),
            selectedIcon: Icon(Icons.home_rounded, color: Color(0xFF0B6E5C)),
            label: 'Inicio',
          ),
          NavigationDestination(
            icon: Icon(Icons.calendar_today_outlined),
            selectedIcon: Icon(Icons.calendar_today_rounded, color: Color(0xFF0B6E5C)),
            label: 'Citas',
          ),
          NavigationDestination(
            icon: Icon(Icons.pets_outlined),
            selectedIcon: Icon(Icons.pets_rounded, color: Color(0xFF0B6E5C)),
            label: 'Mascotas',
          ),
          NavigationDestination(
            icon: Icon(Icons.person_outline),
            selectedIcon: Icon(Icons.person_rounded, color: Color(0xFF0B6E5C)),
            label: 'Perfil',
          ),
        ],
      ),
    );
  }
}

class _InicioTab extends StatefulWidget {
  final ValueChanged<int> onIrA;
  const _InicioTab({required this.onIrA});

  @override
  State<_InicioTab> createState() => _InicioTabState();
}

class _InicioTabState extends State<_InicioTab> {
  List _mascotas = [];
  List _citas = [];
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarDashboard();
  }

  Future<void> _cargarDashboard() async {
    setState(() => _cargando = true);
    try {
      final mascotas = SesionUsuario.id != null
          ? await ApiService.obtenerMascotas(SesionUsuario.id!)
          : [];
      final todasCitas = await ApiService.obtenerCitas();
      final misCitas = todasCitas
          .where((c) =>
              (c['responsable'] ?? '').toString().toLowerCase() ==
              (SesionUsuario.nombre ?? '').toLowerCase())
          .toList();

      if (mounted) {
        setState(() {
          _mascotas = mascotas;
          _citas = misCitas;
          _cargando = false;
        });
      }
    } catch (_) {
      if (mounted) setState(() => _cargando = false);
    }
  }

  void _mostrarAviso(String mensaje) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(mensaje),
        backgroundColor: const Color(0xFF0B6E5C),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);
    const orangeColor = Color(0xFFD97706);
    const orangeBg = Color(0xFFFFF7ED);
    final primerNombre = (SesionUsuario.nombre ?? 'Tutor').split(' ').first;
    final mascotaPrincipal =
        _mascotas.isNotEmpty ? (_mascotas.first['nombre'] ?? 'Toby') : 'tu peludo';

    return Scaffold(
      appBar: PawHeader(
        subtitulo: 'PAW PORTAL PARENTS',
        titulo: 'Inicio',
        actions: [
          IconButton(
            onPressed: _cargarDashboard,
            icon: const Icon(Icons.refresh, color: Colors.white),
            tooltip: 'Actualizar datos',
          ),
        ],
      ),
      body: _cargando
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                const Text(
                  'FAMILIA PAW PORTAL',
                  style: TextStyle(
                    fontSize: 11,
                    fontWeight: FontWeight.bold,
                    color: primaryColor,
                    letterSpacing: 0.8,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  '¡Hola, $primerNombre!',
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                const SizedBox(height: 4),
                const Row(
                  children: [
                    Icon(Icons.circle, size: 8, color: primaryColor),
                    SizedBox(width: 6),
                    Text(
                      'Tus peludos están al día y protegidos',
                      style: TextStyle(fontSize: 13, color: Colors.black54),
                    ),
                  ],
                ),
                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Text(
                      'Mis Mascotas',
                      style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                    EstadoBadge(texto: '${_mascotas.length} REGISTRADAS'),
                  ],
                ),
                const SizedBox(height: 10),

                if (_mascotas.isEmpty)
                  TarjetaClinica(
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Color(0xFFDFF5EF),
                        child: Icon(Icons.pets, color: primaryColor),
                      ),
                      title: const Text(
                        'Sin mascotas registradas',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      subtitle: const Text('Agrega a tu compañero para ver su carnet'),
                      trailing: TextButton(
                        onPressed: () => widget.onIrA(2),
                        child: const Text('Agregar'),
                      ),
                    ),
                  )
                else
                  ..._mascotas.map((m) => Padding(
                        padding: const EdgeInsets.only(bottom: 10),
                        child: TarjetaClinica(
                          child: ListTile(
                            contentPadding: EdgeInsets.zero,
                            leading: const CircleAvatar(
                              radius: 24,
                              backgroundColor: Color(0xFFDFF5EF),
                              child: Icon(Icons.pets, color: primaryColor),
                            ),
                            title: Text(
                              m['nombre'] ?? 'Mascota',
                              style: const TextStyle(
                                fontWeight: FontWeight.bold,
                                fontSize: 16,
                              ),
                            ),
                            subtitle: Text('${m['raza'] ?? 'Mestizo'} • ${m['edad'] ?? ''}'),
                            trailing: const EstadoBadge(
                              texto: 'Al día',
                              icono: Icons.check_circle,
                            ),
                            onTap: () => widget.onIrA(2),
                          ),
                        ),
                      )),

                const SizedBox(height: 14),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.event_available_outlined, color: primaryColor, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'Próxima Cita',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    if (_citas.isNotEmpty)
                      EstadoBadge(
                        texto: _citas.first['estado'] == 'confirmada'
                            ? 'Confirmada'
                            : 'Por confirmar',
                        fondo: const Color(0xFFE0F2FE),
                        textoColor: const Color(0xFF0369A1),
                      )
                    else
                      TextButton(
                        onPressed: () => widget.onIrA(1),
                        child: const Text('Agendar'),
                      ),
                  ],
                ),
                const SizedBox(height: 8),

                if (_citas.isEmpty)
                  TarjetaClinica(
                    color: primaryColor,
                    child: ListTile(
                      contentPadding: EdgeInsets.zero,
                      leading: const CircleAvatar(
                        backgroundColor: Colors.white24,
                        child: Icon(Icons.calendar_month, color: Colors.white),
                      ),
                      title: const Text(
                        'Agenda tu próxima revisión',
                        style: TextStyle(
                          color: Colors.white,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      subtitle: const Text(
                        'Reserva consulta, vacuna o baño en segundos',
                        style: TextStyle(color: Colors.white70, fontSize: 12),
                      ),
                      trailing: ElevatedButton(
                        onPressed: () => widget.onIrA(1),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.white,
                          foregroundColor: primaryColor,
                        ),
                        child: const Text('Reservar'),
                      ),
                    ),
                  )
                else
                  TarjetaClinica(
                    child: Column(
                      children: [
                        Row(
                          children: [
                            Container(
                              width: 58,
                              height: 62,
                              decoration: BoxDecoration(
                                color: primaryColor,
                                borderRadius: BorderRadius.circular(14),
                              ),
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(
                                    (_citas.first['fecha'] ?? '2026-12-25')
                                        .toString()
                                        .split('-')
                                        .last,
                                    style: const TextStyle(
                                      color: Colors.white,
                                      fontSize: 20,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'CITA',
                                    style: TextStyle(
                                      color: Colors.white70,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Row(
                                    children: [
                                      EstadoBadge(
                                        texto: _citas.first['mascota'] ?? 'Mascota',
                                      ),
                                      const SizedBox(width: 6),
                                      Text(
                                        '• ${_citas.first['hora'] ?? ''}',
                                        style: const TextStyle(
                                          fontSize: 12,
                                          color: Colors.black54,
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 4),
                                  Text(
                                    _citas.first['servicio'] ?? 'Consulta General',
                                    style: const TextStyle(
                                      fontSize: 16,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                  const Text(
                                    'Clínica Central Paw Portal',
                                    style: TextStyle(
                                      fontSize: 12,
                                      color: Colors.black54,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 12),
                        Container(
                          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                          decoration: BoxDecoration(
                            color: const Color(0xFFF5F8F7),
                            borderRadius: BorderRadius.circular(10),
                          ),
                          child: const Row(
                            children: [
                              Icon(Icons.location_on_outlined, size: 16, color: primaryColor),
                              SizedBox(width: 6),
                              Expanded(
                                child: Text(
                                  'Av. Bonampak 1420 • Sede Central',
                                  style: TextStyle(fontSize: 12, color: Colors.black87),
                                ),
                              ),
                              Text(
                                '2.4 km',
                                style: TextStyle(
                                  fontSize: 11,
                                  fontWeight: FontWeight.bold,
                                  color: primaryColor,
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 12),
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _mostrarAviso('Abriendo mapa hacia Clínica Central'),
                                icon: const Icon(Icons.near_me_outlined, size: 15),
                                label: const Text('Llegar', style: TextStyle(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => _mostrarAviso('Recordatorio guardado en calendario'),
                                icon: const Icon(Icons.event_note_outlined, size: 15),
                                label: const Text('Agendar', style: TextStyle(fontSize: 11)),
                              ),
                            ),
                            const SizedBox(width: 8),
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => widget.onIrA(1),
                                icon: const Icon(Icons.edit_calendar_outlined, size: 15),
                                label: const Text('Cambiar', style: TextStyle(fontSize: 11)),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),

                const SizedBox(height: 18),

                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    const Row(
                      children: [
                        Icon(Icons.notifications_active_outlined, color: orangeColor, size: 20),
                        SizedBox(width: 6),
                        Text(
                          'Salud Preventiva',
                          style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    TextButton(
                      onPressed: () => widget.onIrA(2),
                      child: const Text('Ver carnet'),
                    ),
                  ],
                ),
                const SizedBox(height: 6),

                TarjetaClinica(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          const CircleAvatar(
                            radius: 22,
                            backgroundColor: Color(0xFFFEF3C7),
                            child: Icon(Icons.medication_outlined, color: orangeColor),
                          ),
                          const SizedBox(width: 12),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                  children: [
                                    Expanded(
                                      child: Text(
                                        'Antiparasitario de $mascotaPrincipal',
                                        style: const TextStyle(
                                          fontWeight: FontWeight.bold,
                                          fontSize: 15,
                                        ),
                                        overflow: TextOverflow.ellipsis,
                                      ),
                                    ),
                                    const EstadoBadge(
                                      texto: 'Próxima dosis',
                                      fondo: orangeBg,
                                      textoColor: orangeColor,
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 4),
                                const Text(
                                  'Vence su dosis trimestral preventiva. Protege contra pulgas y parásitos internos.',
                                  style: TextStyle(fontSize: 12, color: Colors.black54),
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 12),
                      Row(
                        children: [
                          Expanded(
                            child: OutlinedButton(
                              onPressed: () => widget.onIrA(1),
                              child: const Text('Pedir Cita'),
                            ),
                          ),
                          const SizedBox(width: 10),
                          Expanded(
                            child: ElevatedButton.icon(
                              onPressed: () => _mostrarAviso('Solicitud de reposición enviada a farmacia'),
                              icon: const Icon(Icons.shopping_bag_outlined, size: 16),
                              label: const Text('Reposición'),
                            ),
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 18),

                TarjetaClinica(
                  padding: EdgeInsets.zero,
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: const BoxDecoration(
                          gradient: LinearGradient(
                            colors: [Color(0xFF0B6E5C), Color(0xFF149980)],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          borderRadius: BorderRadius.vertical(top: Radius.circular(20)),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Container(
                                  padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                                  decoration: BoxDecoration(
                                    color: Colors.white24,
                                    borderRadius: BorderRadius.circular(20),
                                  ),
                                  child: const Text(
                                    'CONSEJO DEL MES',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ),
                                const SizedBox(width: 8),
                                const Text(
                                  'Paw Portal Wellness',
                                  style: TextStyle(color: Colors.white70, fontSize: 12),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            const Text(
                              'Cuidado dental: la clave para un aliento sano y longevidad',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 17,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.all(16),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'El sarro acumulado puede derivar en problemas renales. Cepillar los dientes de tu mascota 2 veces por semana o usar premios enzimáticos reduce el sarro hasta un 70%.',
                              style: TextStyle(fontSize: 12.5, color: Colors.black87, height: 1.4),
                            ),
                            const SizedBox(height: 10),
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                const Text(
                                  'Por Equipo Médico Paw Portal',
                                  style: TextStyle(fontSize: 11, color: Colors.black54),
                                ),
                                TextButton(
                                  onPressed: () => _mostrarAviso('Consejo guardado en tus favoritos'),
                                  child: const Text('Guardar tip →'),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
    );
  }
}