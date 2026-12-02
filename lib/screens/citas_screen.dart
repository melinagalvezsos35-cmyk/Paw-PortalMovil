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
          .where(
            (c) =>
                (c['responsable'] ?? '').toString().toLowerCase() ==
                (SesionUsuario.nombre ?? '').toLowerCase(),
          )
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

  String _formatearHora12(int hora12, int minutos, String periodo) {
    final h = hora12.toString().padLeft(2, '0');
    final m = minutos.toString().padLeft(2, '0');
    return '$h:$m $periodo';
  }

  String _formatearFechaBonita(String? fechaRaw) {
    if (fechaRaw == null || fechaRaw.trim().isEmpty) return '';
    final limpia = fechaRaw.split('T').first.split(' ').first.trim();
    final partes = limpia.split('-');
    if (partes.length != 3) return limpia;

    const meses = [
      'Ene', 'Feb', 'Mar', 'Abr', 'May', 'Jun',
      'Jul', 'Ago', 'Sep', 'Oct', 'Nov', 'Dic',
    ];

    final anio = partes[0];
    final mesIdx = int.tryParse(partes[1]);
    final dia = partes[2].padLeft(2, '0');

    if (mesIdx == null || mesIdx < 1 || mesIdx > 12) return limpia;
    return '$dia ${meses[mesIdx - 1]} $anio';
  }

  String _formatearHoraBonita(String? horaRaw) {
    if (horaRaw == null || horaRaw.trim().isEmpty) return '';
    final h = horaRaw.trim();
    if (h.toUpperCase().contains('AM') || h.toUpperCase().contains('PM')) {
      final partes = h.split(':');
      if (partes.length == 2) {
        final hora = partes[0].padLeft(2, '0');
        return '$hora:${partes[1]}';
      }
      return h;
    }

    final partes = h.split(':');
    if (partes.length < 2) return h;

    final hora24 = int.tryParse(partes[0]);
    final minutos = partes[1].padLeft(2, '0');
    if (hora24 == null) return h;

    final sufijo = hora24 >= 12 ? 'PM' : 'AM';
    final hora12 = hora24 == 0 ? 12 : (hora24 > 12 ? hora24 - 12 : hora24);
    return '${hora12.toString().padLeft(2, '0')}:$minutos $sufijo';
  }

  // EDITAR CITA
  Future<void> _abrirModalEditarCita(Map<String, dynamic> cita) async {
    final formKey = GlobalKey<FormState>();

    final mascotaCtrl = TextEditingController(
      text: (cita['mascota'] ?? '').toString(),
    );
    final responsableCtrl = TextEditingController(
      text: (cita['responsable'] ?? '').toString(),
    );
    final telCita =
        (cita['telefono_principal'] ?? cita['telefono'] ?? '').toString();
    final telefonoCtrl = TextEditingController(
      text: telCita.isNotEmpty ? telCita : (SesionUsuario.telefono ?? ''),
    );
    final telSecCita = (cita['telefono_secundario'] ?? '').toString();
    final telefonoSecCtrl = TextEditingController(
      text: telSecCita.isNotEmpty
          ? telSecCita
          : (SesionUsuario.telefonoSecundario ?? ''),
    );
    bool mostrarTelefonoSecundario = telefonoSecCtrl.text.trim().isNotEmpty;

    final fechaCtrl = TextEditingController(
      text: (cita['fecha'] ?? '').toString().split('T').first,
    );
    final horaCtrl = TextEditingController(
      text: (cita['hora'] ?? '').toString(),
    );
    final servicioCtrl = TextEditingController(
      text: (cita['servicio'] ?? '').toString(),
    );

    await showModalBottomSheet(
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
                    'Editar Cita',
                    style: TextStyle(
                      fontSize: 20,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: mascotaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de la mascota',
                      prefixIcon: Icon(Icons.pets),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa el nombre de la mascota'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: responsableCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Responsable',
                      prefixIcon: Icon(Icons.person_outline),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa el responsable'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: telefonoCtrl,
                    keyboardType: TextInputType.phone,
                    inputFormatters: [
                      FilteringTextInputFormatter.digitsOnly,
                    ],
                    decoration: const InputDecoration(
                      labelText: 'Teléfono de contacto',
                      prefixIcon: Icon(Icons.phone_outlined),
                    ),
                    validator: (v) => v == null || v.trim().length < 8
                        ? 'Ingresa un teléfono válido'
                        : null,
                  ),
                  if (!mostrarTelefonoSecundario)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setModalState(
                          () => mostrarTelefonoSecundario = true,
                        ),
                        icon: const Icon(Icons.add_call, size: 18),
                        label: const Text('Agregar otro teléfono de contacto'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0B6E5C),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    )
                  else ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: telefonoSecCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [
                        FilteringTextInputFormatter.digitsOnly,
                      ],
                      decoration: InputDecoration(
                        labelText: 'Otro teléfono de contacto (opcional)',
                        prefixIcon: const Icon(Icons.contact_phone_outlined),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setModalState(() {
                            telefonoSecCtrl.clear();
                            mostrarTelefonoSecundario = false;
                          }),
                        ),
                      ),
                    ),
                  ],
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: fechaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Fecha (AAAA-MM-DD)',
                      prefixIcon: Icon(Icons.calendar_today),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa la fecha'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: horaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Hora',
                      prefixIcon: Icon(Icons.access_time),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa la hora'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: servicioCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Servicio',
                      prefixIcon: Icon(Icons.medical_services_outlined),
                    ),
                    validator: (v) => v == null || v.trim().isEmpty
                        ? 'Ingresa el servicio'
                        : null,
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;

                        final telSec = telefonoSecCtrl.text.trim();
                        SesionUsuario.actualizarPerfil(
                          telefonoUsuario: telefonoCtrl.text.trim(),
                          telefonoSecundarioUsuario: telSec,
                        );

                        final datos = {
                          'mascota': mascotaCtrl.text.trim(),
                          'responsable': responsableCtrl.text.trim(),
                          'telefono_principal': telefonoCtrl.text.trim(),
                          'telefono_secundario':
                              telSec.isNotEmpty ? telSec : null,
                          'fecha': fechaCtrl.text.trim(),
                          'hora': horaCtrl.text.trim(),
                          'servicio': servicioCtrl.text.trim(),
                          'empleado_asignado':
                              cita['empleado_asignado'] ?? 'Por asignar',
                          'dejo_ine': cita['dejo_ine'] ?? false,
                          'servicio_pagado':
                              cita['servicio_pagado'] ?? false,
                          'estado': cita['estado'] ?? 'por_confirmar',
                        };

                        final idCita = int.tryParse(cita['id'].toString());

                        if (idCita == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text('No se encontró el ID de la cita'),
                            ),
                          );
                          return;
                        }

                        final ok = await ApiService.actualizarCita(
                          idCita,
                          datos,
                        );

                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);

                        if (ok) {
                          await _cargarDatos();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Cita actualizada correctamente'),
                                backgroundColor: Color(0xFF0B6E5C),
                              ),
                            );
                          }
                        } else {
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('No se pudo actualizar la cita'),
                                backgroundColor: Colors.red,
                              ),
                            );
                          }
                        }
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
      ),
    );

    mascotaCtrl.dispose();
    responsableCtrl.dispose();
    telefonoCtrl.dispose();
    telefonoSecCtrl.dispose();
    fechaCtrl.dispose();
    horaCtrl.dispose();
    servicioCtrl.dispose();
  }

  // CANCELAR CITA SIN ELIMINARLA DE LA BASE DE DATOS
  Future<void> _cancelarCita(Map<String, dynamic> cita) async {
    final confirmar = await showDialog<bool>(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Cancelar cita'),
        content: Text(
          '¿Estás seguro de que deseas cancelar la cita de ${cita['mascota']}? El registro se conservará en el sistema.',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Volver'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Sí, cancelar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final idCita = int.tryParse(cita['id'].toString());

    if (idCita == null) return;

    final ok = await ApiService.eliminarCita(idCita);

    if (!mounted) return;

    if (ok) {
      await _cargarDatos();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('La cita se canceló correctamente'),
            backgroundColor: Color(0xFF0B6E5C),
          ),
        );
      }
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo cancelar la cita'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  void _abrirModalAgendarCita() {
    final formKey = GlobalKey<FormState>();
    final mascotaCtrl = TextEditingController(
      text: _misMascotas.isNotEmpty ? _misMascotas.first['nombre'] : '',
    );
    final telefonoCtrl = TextEditingController(
      text: SesionUsuario.telefono ?? '',
    );
    final telefonoSecCtrl = TextEditingController(
      text: SesionUsuario.telefonoSecundario ?? '',
    );
    bool mostrarTelefonoSecundario = telefonoSecCtrl.text.trim().isNotEmpty;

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
                  if (!mostrarTelefonoSecundario)
                    Align(
                      alignment: Alignment.centerLeft,
                      child: TextButton.icon(
                        onPressed: () => setModalState(
                          () => mostrarTelefonoSecundario = true,
                        ),
                        icon: const Icon(Icons.add_call, size: 18),
                        label: const Text('Agregar otro teléfono de contacto'),
                        style: TextButton.styleFrom(
                          foregroundColor: const Color(0xFF0B6E5C),
                          padding: const EdgeInsets.symmetric(vertical: 4),
                        ),
                      ),
                    )
                  else ...[
                    const SizedBox(height: 12),
                    TextFormField(
                      controller: telefonoSecCtrl,
                      keyboardType: TextInputType.phone,
                      inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                      decoration: InputDecoration(
                        labelText: 'Otro teléfono de contacto (opcional)',
                        hintText: 'Ej. Familiar o emergencia',
                        prefixIcon: const Icon(Icons.contact_phone_outlined),
                        suffixIcon: IconButton(
                          icon: const Icon(Icons.close, size: 18),
                          onPressed: () => setModalState(() {
                            telefonoSecCtrl.clear();
                            mostrarTelefonoSecundario = false;
                          }),
                        ),
                      ),
                    ),
                  ],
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
                        final telPrincipal = telefonoCtrl.text.trim();
                        final telSec = telefonoSecCtrl.text.trim();

                        SesionUsuario.actualizarPerfil(
                          telefonoUsuario: telPrincipal,
                          telefonoSecundarioUsuario: telSec,
                        );

                        final ok = await ApiService.agendarCita(
                          mascota: mascotaCtrl.text.trim(),
                          responsable: SesionUsuario.nombre ?? 'Cliente Móvil',
                          telefono: telPrincipal,
                          telefonoSecundario:
                              telSec.isNotEmpty ? telSec : null,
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
          IconButton(
            onPressed: _cargarDatos,
            icon: const Icon(Icons.refresh, color: Colors.white),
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
                    ButtonSegment(
                      value: 'cancelada',
                      label: Text('Canceladas'),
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
                    final estado = cita['estado']?.toString() ?? '';
                    final confirmada = estado == 'confirmada';
                    final cancelada = estado == 'cancelada';
                    final fechaFormateada = _formatearFechaBonita(
                      cita['fecha']?.toString(),
                    );
                    final horaFormateada = _formatearHoraBonita(
                      cita['hora']?.toString(),
                    );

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
                                  texto: cancelada
                                      ? 'Cancelada'
                                      : confirmada
                                          ? 'Confirmada'
                                          : 'Por Confirmar',
                                  fondo: cancelada
                                      ? const Color(0xFFFEE2E2)
                                      : confirmada
                                          ? const Color(0xFFDFF5EF)
                                          : const Color(0xFFFEF3C7),
                                  textoColor: cancelada
                                      ? Colors.red
                                      : confirmada
                                          ? primaryColor
                                          : const Color(0xFFB45309),
                                  icono: cancelada
                                      ? Icons.cancel
                                      : confirmada
                                          ? Icons.check_circle
                                          : Icons.schedule,
                                ),
                                Text(
                                  '$fechaFormateada • $horaFormateada',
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
                                cita['mascota']?.toString() ?? '',
                                style: const TextStyle(
                                  fontSize: 17,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                              subtitle: Text(
                                cita['servicio']?.toString() ?? '',
                              ),
                            ),
                            Container(
                              width: double.infinity,
                              padding: const EdgeInsets.all(10),
                              decoration: BoxDecoration(
                                color: const Color(0xFFFFF7ED),
                                borderRadius: BorderRadius.circular(10),
                              ),
                              child: Text(
                                cancelada
                                    ? 'Esta cita fue cancelada.'
                                    : 'Traer a ${cita['mascota']} 10 min antes con correa o transportadora.',
                                style: const TextStyle(
                                  fontSize: 12,
                                  color: Color(0xFF9A3412),
                                ),
                              ),
                            ),
                            if (!cancelada) ...[
                              const SizedBox(height: 10),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _abrirModalEditarCita(
                                        Map<String, dynamic>.from(cita),
                                      ),
                                      icon: const Icon(Icons.edit_outlined),
                                      label: const Text('Editar'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: primaryColor,
                                      ),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: ElevatedButton.icon(
                                      onPressed: () => _cancelarCita(
                                        Map<String, dynamic>.from(cita),
                                      ),
                                      icon: const Icon(Icons.cancel_outlined),
                                      label: const Text('Cancelar'),
                                      style: ElevatedButton.styleFrom(
                                        backgroundColor: Colors.red,
                                        foregroundColor: Colors.white,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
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