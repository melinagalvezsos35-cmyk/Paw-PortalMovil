import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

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
  int _citasSinVer = 0;

  @override
  void initState() {
    super.initState();
    _cargarDatos(primeraCarga: true);
  }

  Future<void> _cargarDatos({
    bool primeraCarga = false,
    bool limpiarBadge = false,
  }) async {
    setState(() {
      _isLoading = true;
      if (limpiarBadge) _citasSinVer = 0;
    });
    try {
      final todasCitas = await ApiService.obtenerCitas();
      final mascotas = SesionUsuario.id != null
          ? await ApiService.obtenerMascotas(SesionUsuario.id!)
          : [];

      final filtradas = todasCitas
          .where(
            (c) =>
                (c['responsable'] ?? '').toString().toLowerCase() ==
                (SesionUsuario.nombre ?? '').toLowerCase(),
          )
          .toList();

      if (mounted) {
        setState(() {
          if (!primeraCarga &&
              !limpiarBadge &&
              filtradas.length > _citas.length) {
            _citasSinVer = filtradas.length - _citas.length;
          }
          _citas = filtradas;
          _misMascotas = mascotas;
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  String _formatearHora12(int hora12, int minutos, String periodo) {
    final h = hora12.toString().padLeft(2, '0');
    final m = minutos.toString().padLeft(2, '0');
    return '$h:$m $periodo';
  }

  void _abrirModalAgendarCita() {
    final formKey = GlobalKey<FormState>();
    final mascotaCtrl = TextEditingController(
      text: _misMascotas.isNotEmpty ? _misMascotas.first['nombre'] : '',
    );
    final telefonoCtrl = TextEditingController();
    final fechaCtrl = TextEditingController(text: '2026-12-05');
    int horaSeleccionada = 9;
    int minutoSeleccionado = 30;
    String periodo = 'AM';
    final horaCtrl = TextEditingController(
      text: _formatearHora12(horaSeleccionada, minutoSeleccionado, periodo),
    );
    String servicioSeleccionado = 'Consulta General y Revisión';

    Future<void> seleccionarFecha(BuildContext ctx) async {
      final inicial =
          DateTime.tryParse(fechaCtrl.text) ?? DateTime(2026, 12, 5);
      final elegida = await showDatePicker(
        context: ctx,
        initialDate: inicial,
        firstDate: DateTime(2026, 1, 1),
        lastDate: DateTime(2030, 12, 31),
        helpText: 'Selecciona la fecha de la cita',
        cancelText: 'Cancelar',
        confirmText: 'Aceptar',
      );
      if (elegida != null) {
        final y = elegida.year.toString().padLeft(4, '0');
        final m = elegida.month.toString().padLeft(2, '0');
        final d = elegida.day.toString().padLeft(2, '0');
        fechaCtrl.text = '$y-$m-$d';
      }
    }

    Future<void> seleccionarHoraMinimalista(
      BuildContext ctx,
      StateSetter setModalState,
    ) async {
      int tempHora = horaSeleccionada;
      int tempMinuto = minutoSeleccionado;
      String tempPeriodo = periodo;

      void subirHora(StateSetter setDialogState) {
        setDialogState(() {
          tempHora = tempHora >= 12 ? 1 : tempHora + 1;
        });
      }

      void bajarHora(StateSetter setDialogState) {
        setDialogState(() {
          tempHora = tempHora <= 1 ? 12 : tempHora - 1;
        });
      }

      void subirMinuto(StateSetter setDialogState) {
        setDialogState(() {
          tempMinuto = tempMinuto >= 55 ? 0 : tempMinuto + 5;
        });
      }

      void bajarMinuto(StateSetter setDialogState) {
        setDialogState(() {
          tempMinuto = tempMinuto <= 0 ? 55 : tempMinuto - 5;
        });
      }

    final resultado = await showDialog(
        context: ctx,
        builder: (dialogCtx) {
          const primaryColor = Color(0xFF0B6E5C);
          const surfaceSuave = Color(0xFFF4F7F6);
          return StatefulBuilder(
            builder: (dialogCtx, setDialogState) {
              return AlertDialog(
                backgroundColor: Colors.white,
                surfaceTintColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(24),
                ),
                titlePadding: const EdgeInsets.fromLTRB(22, 22, 22, 8),
                contentPadding: const EdgeInsets.fromLTRB(22, 8, 22, 12),
                actionsPadding: const EdgeInsets.fromLTRB(16, 0, 16, 16),
                title: const Text(
                  'Hora de la cita',
                  style: TextStyle(
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF0F172A),
                  ),
                ),
                content: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Column(
                          children: [
                            IconButton(
                              onPressed: () => subirHora(setDialogState),
                              icon: const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 28,
                              ),
                              color: primaryColor,
                              visualDensity: VisualDensity.compact,
                            ),
                            Container(
                              width: 68,
                              height: 60,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: surfaceSuave,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primaryColor.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                tempHora.toString().padLeft(2, '0'),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => bajarHora(setDialogState),
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 28,
                              ),
                              color: primaryColor,
                              visualDensity: VisualDensity.compact,
                            ),
                            const Text(
                              'Hora',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                        const Padding(
                          padding: EdgeInsets.symmetric(
                            horizontal: 8,
                            vertical: 20,
                          ),
                          child: Text(
                            ':',
                            style: TextStyle(
                              fontSize: 28,
                              fontWeight: FontWeight.bold,
                              color: Color(0xFF0F172A),
                            ),
                          ),
                        ),
                        Column(
                          children: [
                            IconButton(
                              onPressed: () => subirMinuto(setDialogState),
                              icon: const Icon(
                                Icons.keyboard_arrow_up_rounded,
                                size: 28,
                              ),
                              color: primaryColor,
                              visualDensity: VisualDensity.compact,
                            ),
                            Container(
                              width: 68,
                              height: 60,
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: surfaceSuave,
                                borderRadius: BorderRadius.circular(16),
                                border: Border.all(
                                  color: primaryColor.withValues(alpha: 0.25),
                                ),
                              ),
                              child: Text(
                                tempMinuto.toString().padLeft(2, '0'),
                                style: const TextStyle(
                                  fontSize: 28,
                                  fontWeight: FontWeight.bold,
                                  color: Color(0xFF0F172A),
                                ),
                              ),
                            ),
                            IconButton(
                              onPressed: () => bajarMinuto(setDialogState),
                              icon: const Icon(
                                Icons.keyboard_arrow_down_rounded,
                                size: 28,
                              ),
                              color: primaryColor,
                              visualDensity: VisualDensity.compact,
                            ),
                            const Text(
                              'Min',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.black45,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(width: 12),
                        Column(
                          children: [
                            _BotonPeriodoMinimal(
                              texto: 'AM',
                              activo: tempPeriodo == 'AM',
                              onTap: () =>
                                  setDialogState(() => tempPeriodo = 'AM'),
                            ),
                            const SizedBox(height: 8),
                            _BotonPeriodoMinimal(
                              texto: 'PM',
                              activo: tempPeriodo == 'PM',
                              onTap: () =>
                                  setDialogState(() => tempPeriodo = 'PM'),
                            ),
                            const SizedBox(height: 22),
                          ],
                        ),
                      ],
                    ),
                  ],
                ),
                actions: [
                  TextButton(
                    onPressed: () => Navigator.pop(dialogCtx),
                    child: const Text(
                      'Cancelar',
                      style: TextStyle(color: Colors.black54),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: () => Navigator.pop(dialogCtx, {
                      'hora': tempHora,
                      'minuto': tempMinuto,
                      'periodo': tempPeriodo,
                    }),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryColor,
                      foregroundColor: Colors.white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Text('Listo'),
                  ),
                ],
              );
            },
          );
        },
      );

      if (resultado != null) {
        setModalState(() {
          horaSeleccionada = resultado['hora'] as int;
          minutoSeleccionado = resultado['minuto'] as int;
          periodo = resultado['periodo'] as String;
          horaCtrl.text = _formatearHora12(
            horaSeleccionada,
            minutoSeleccionado,
            periodo,
          );
        });
      }
    }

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
                            if (v != null) {
                              setModalState(() => mascotaCtrl.text = v);
                            }
                          },
                        )
                      : TextFormField(
                          controller: mascotaCtrl,
                          decoration: const InputDecoration(
                            labelText: 'Nombre de la mascota *',
                            prefixIcon: Icon(Icons.pets),
                          ),
                          validator: (v) => (v == null || v.trim().isEmpty)
                              ? 'Ingresa el nombre'
                              : null,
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
                      if (v != null) {
                        setModalState(() => servicioSeleccionado = v);
                      }
                    },
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [FilteringTextInputFormatter.digitsOnly],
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
                  TextFormField(
                    controller: fechaCtrl,
                    readOnly: true,
                    onTap: () => seleccionarFecha(ctx),
                    decoration: const InputDecoration(
                      labelText: 'Fecha *',
                      prefixIcon: Icon(Icons.calendar_today),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Selecciona una fecha'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: horaCtrl,
                    readOnly: true,
                    onTap: () => seleccionarHoraMinimalista(ctx, setModalState),
                    decoration: const InputDecoration(
                      labelText: 'Hora *',
                      prefixIcon: Icon(Icons.access_time),
                      suffixIcon: Icon(Icons.arrow_drop_down),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Selecciona una hora'
                        : null,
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
                          _cargarDatos(limpiarBadge: true);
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
            label: Text('$_citasSinVer'),
            isLabelVisible: _citasSinVer > 0,
            child: IconButton(
              onPressed: () => _cargarDatos(limpiarBadge: true),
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
                          icon: const Icon(
                            Icons.calendar_today_rounded,
                            size: 18,
                          ),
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
                    ButtonSegment(
                      value: 'confirmada',
                      label: Text('Confirmadas'),
                    ),
                    ButtonSegment(
                      value: 'por_confirmar',
                      label: Text('Pendientes'),
                    ),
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
                                  texto: confirmada
                                      ? 'Confirmada'
                                      : 'Por Confirmar',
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

class _BotonPeriodoMinimal extends StatelessWidget {
  final String texto;
  final bool activo;
  final VoidCallback onTap;

  const _BotonPeriodoMinimal({
    required this.texto,
    required this.activo,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Container(
        width: 48,
        height: 36,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: activo ? primaryColor : const Color(0xFFF4F7F6),
          borderRadius: BorderRadius.circular(10),
        ),
        child: Text(
          texto,
          style: TextStyle(
            fontSize: 12,
            fontWeight: FontWeight.bold,
            color: activo ? Colors.white : Colors.black54,
          ),
        ),
      ),
    );
  }
}