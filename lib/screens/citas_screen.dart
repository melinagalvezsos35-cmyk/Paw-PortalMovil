import 'package:flutter/material.dart';
import '../services/api_service.dart';
import '../utils/sesion_usuario.dart';
import '../widgets/paw_header.dart';
import '../widgets/paw_ui.dart';

class CitasScreen extends StatefulWidget {
  const CitasScreen({super.key});

  @override
  State<CitasScreen> createState() => _CitasScreenState();
}

class _CitasScreenState extends State<CitasScreen> {
  List<dynamic> _citas = [];
  List<dynamic> _misMascotas = [];
  String _filtroEstado = 'todas';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarDatos();
  }

  Future<void> _cargarDatos() async {
    setState(() => _isLoading = true);
    try {
      final todasCitas = await ApiService.obtenerCitas();
      final mascotas = SesionUsuario.id != null
          ? await ApiService.obtenerMascotas(SesionUsuario.id!)
          : [];

      final filtradas = todasCitas
          .where((c) =>
              (c['responsable'] ?? '').toString().toLowerCase() ==
              (SesionUsuario.nombre ?? '').toLowerCase())
          .toList();

      if (mounted) {
        setState(() {
          _citas = filtradas;
          _misMascotas = mascotas;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _abrirModalAgendarCita() {
    final formKey = GlobalKey<FormState>();
    final mascotaCtrl = TextEditingController(
      text: _misMascotas.isNotEmpty ? _misMascotas.first['nombre'] : '',
    );
    final telefonoCtrl = TextEditingController();
    final fechaCtrl = TextEditingController(text: '2026-12-05');
    final horaCtrl = TextEditingController(text: '10:30');
    String servicioSeleccionado = 'Consulta General y Revisión';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.white,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(24)),
      ),
      builder: (ctx) => StatefulBuilder(
        builder: (ctx, setModalState) => Padding(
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
                    'Reservar Nueva Cita',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  _misMascotas.isNotEmpty
                      ? DropdownButtonFormField<String>(
                          initialValue: mascotaCtrl.text,
                          decoration: const InputDecoration(
                            labelText: 'Selecciona tu mascota',
                            prefixIcon: Icon(Icons.pets),
                          ),
                          items: _misMascotas
                              .map<DropdownMenuItem<String>>(
                                (m) => DropdownMenuItem<String>(
                                  value: m['nombre'],
                                  child: Text(m['nombre']),
                                ),
                              )
                              .toList(),
                          onChanged: (v) {
                            if (v != null) setModalState(() => mascotaCtrl.text = v);
                          },
                        )
                      : TextFormField(
                          controller: mascotaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la mascota *',
                            prefixIcon: Icon(Icons.pets),
                          ),
                          validator: (v) =>
                              (v == null || v.trim().isEmpty) ? 'Ingresa el nombre' : null,
                        ),
                  const SizedBox(height: 12),
                  DropdownButtonFormField<String>(
                    initialValue: servicioSeleccionado,
                    decoration: const InputDecoration(
                      labelText: 'Motivo de consulta',
                      prefixIcon: Icon(Icons.medical_services_outlined),
                    ),
                    items: const [
                      DropdownMenuItem(
                        value: 'Consulta General y Revisión',
                        child: Text('Consulta General y Revisión'),
                      ),
                      DropdownMenuItem(
                        value: 'Vacunación y Refuerzo',
                        child: Text('Vacunación y Refuerzo'),
                      ),
                      DropdownMenuItem(
                        value: 'Estética y Baño',
                        child: Text('Estética y Baño'),
                      ),
                      DropdownMenuItem(
                        value: 'Desparasitación',
                        child: Text('Desparasitación'),
                      ),
                    ],
                    onChanged: (v) {
                      if (v != null) setModalState(() => servicioSeleccionado = v);
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    decoration: const InputDecoration(
                      labelText: 'Teléfono de contacto *',
                      hintText: 'Ej. 9981234567',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().length < 8)
                        ? 'Ingresa un teléfono válido'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: fechaCtrl,
                          decoration: const InputDecoration(labelText: 'Fecha'),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Requerida' : null,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: horaCtrl,
                          decoration: const InputDecoration(labelText: 'Hora'),
                          validator: (v) =>
                              (v == null || v.isEmpty) ? 'Requerida' : null,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        final ok = await ApiService.agendarCita(
                          mascota: mascotaCtrl.text.trim(),
                          responsable: SesionUsuario.nombre ?? 'Cliente Móvil',
                          telefono: telefonoCtrl.text.trim(),
                          fecha: fechaCtrl.text.trim(),
                          hora: horaCtrl.text.trim(),
                          servicio: servicioSeleccionado,
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (ok) {
                          _cargarDatos();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Solicitud enviada a recepción'),
                                backgroundColor: Color(0xFF0B6E5C),
                              ),
                            );
                          }
                        }
                      },
                      child: const Text(
                        'Confirmar Solicitud',
                        style: TextStyle(fontWeight: FontWeight.bold),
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

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);
    final citasVisibles = _filtroEstado == 'todas'
        ? _citas
        : _citas.where((c) => c['estado'] == _filtroEstado).toList();

    return Scaffold(
      appBar: PawHeader(
        subtitulo: 'PAW PORTAL PARENTS',
        titulo: 'Mis Citas',
        actions: [
          Badge(
            label: Text('${_citas.length}'),
            isLabelVisible: _citas.isNotEmpty,
            child: IconButton(
              onPressed: _cargarDatos,
              icon: const Icon(Icons.refresh, color: Colors.white),
            ),
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : ListView(
              padding: const EdgeInsets.all(16),
              children: [
                TarjetaClinica(
                  color: primaryColor,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        '¿Tu peludo necesita revisión?',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Agenda en sencillos pasos con su médico de confianza.',
                        style: TextStyle(color: Colors.white70, fontSize: 13),
                      ),
                      const SizedBox(height: 14),
                      SizedBox(
                        width: double.infinity,
                        height: 46,
                        child: ElevatedButton.icon(
                          onPressed: _abrirModalAgendarCita,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.white,
                            foregroundColor: primaryColor,
                          ),
                          icon: const Icon(Icons.calendar_today_rounded, size: 18),
                          label: const Text(
                            '+ Reservar Nueva Cita',
                            style: TextStyle(fontWeight: FontWeight.bold),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 16),

                SegmentedButton<String>(
                  segments: const [
                    ButtonSegment(value: 'todas', label: Text('Todas')),
                    ButtonSegment(value: 'confirmada', label: Text('Confirmadas')),
                    ButtonSegment(value: 'por_confirmar', label: Text('Pendientes')),
                  ],
                  selected: {_filtroEstado},
                  onSelectionChanged: (nuevo) =>
                      setState(() => _filtroEstado = nuevo.first),
                ),
                const SizedBox(height: 16),

                if (citasVisibles.isEmpty)
                  const Padding(
                    padding: EdgeInsets.only(top: 32),
                    child: Center(
                      child: Text(
                        'No hay citas en esta categoría.',
                        style: TextStyle(color: Colors.black54),
                      ),
                    ),
                  )
                else
                  ...citasVisibles.map((cita) {
                    final confirmada = cita['estado'] == 'confirmada';
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 12),
                      child: TarjetaClinica(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              mainAxisAlignment: MainAxisAlignment.spaceBetween,
                              children: [
                                EstadoBadge(
                                  texto: confirmada ? 'Confirmada' : 'Por Confirmar',
                                  fondo: confirmada
                                      ? const Color(0xFFDFF5EF)
                                      : const Color(0xFFFEF3C7),
                                  textoColor: confirmada
                                      ? primaryColor
                                      : const Color(0xFFB45309),
                                  icono: confirmada
                                      ? Icons.check_circle
                                      : Icons.schedule,
                                ),
                                Text(
                                  '${cita['fecha']} • ${cita['hora']}',
                                  style: const TextStyle(
                                    fontSize: 12,
                                    fontWeight: FontWeight.bold,
                                    color: primaryColor,
                                  ),
                                ),
                              ],
                            ),
                            ListTile(
                              contentPadding: EdgeInsets.zero,
                              leading: const CircleAvatar(
                                backgroundColor: Color(0xFFDFF5EF),
                                child: Icon(Icons.pets, color: primaryColor),
                              ),
                              title: Text(
                                cita['mascota'],
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(cita['servicio']),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                'Traer a ${cita['mascota']} 10 min antes con correa o transportadora.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9A3412),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ),
                    );
                  }),
              ],
            ),
    );
  }
}