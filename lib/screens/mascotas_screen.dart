import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import '../services/api_service.dart';
import '../utils/sesion_usuario.dart';
import '../widgets/paw_header.dart';
import '../widgets/paw_ui.dart';
import '../models/mascota_model.dart';

class MascotasScreen extends StatefulWidget {
  final ValueChanged<int>? onIrA;
  const MascotasScreen({super.key, this.onIrA});

  @override
  State<MascotasScreen> createState() => _MascotasScreenState();
}

class _MascotasScreenState extends State<MascotasScreen> {
  var _mascotas = [];
  int _indiceSeleccionado = 0;
  int _subTabSeleccionado = 0;
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _cargarMascotas();
  }

  Future<void> _cargarMascotas() async {
    setState(() => _isLoading = true);
    if (SesionUsuario.id == null) {
      setState(() {
        _mascotas = [];
        _isLoading = false;
      });
      return;
    }

    try {
      final lista = await ApiService.obtenerMascotas(SesionUsuario.id!);
      if (mounted) {
        setState(() {
          _mascotas = lista;
          if (_indiceSeleccionado >= _mascotas.length) {
            _indiceSeleccionado = 0;
          }
          _isLoading = false;
        });
      }
    } catch (e) {
      if (mounted) setState(() => _isLoading = false);
    }
  }

  void _abrirModalEditarMascota(Map<String, dynamic> mascota) {
    final formKey = GlobalKey<FormState>();

    final nombreCtrl = TextEditingController(
      text: mascota['nombre']?.toString() ?? '',
    );
    final razaCtrl = TextEditingController(
      text: mascota['raza']?.toString() ?? '',
    );
    final edadCtrl = TextEditingController(
      text: mascota['edad']?.toString().replaceAll(' años', '') ?? '',
    );
    final pesoCtrl = TextEditingController(
      text: mascota['peso']?.toString().replaceAll(' kg', '') ?? '',
    );
    final alergiasCtrl = TextEditingController(
      text: mascota['alergias']?.toString() ?? 'Ninguna conocida',
    );

    String especie = mascota['especie']?.toString() ?? 'Canino';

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
                    'Editar Mascota',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Canino',
                        label: Text('Perro'),
                        icon: Icon(Icons.pets),
                      ),
                      ButtonSegment(
                        value: 'Felino',
                        label: Text('Gato'),
                        icon: Icon(Icons.cruelty_free),
                      ),
                    ],
                    selected: {especie},
                    onSelectionChanged: (v) {
                      setModalState(() => especie = v.first);
                    },
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de tu peludo *',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresa el nombre'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: razaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Raza *',
                      prefixIcon: Icon(Icons.pets_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Ingresa la raza' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: edadCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Edad (años) *',
                            hintText: 'Ej. 2',
                            suffixText: 'años',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Requerida';
                            }
                            final n = int.tryParse(v.trim());
                            if (n == null || n < 0) return 'Inválida';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: pesoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Peso (kg) *',
                            hintText: 'Ej. 12.5',
                            suffixText: 'kg',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Requerido';
                            }
                            final p = double.tryParse(v.trim());
                            if (p == null || p <= 0) return 'Inválido';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alergiasCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alergias o alerta médica (opcional)',
                      hintText: 'Ej. Ninguna conocida',
                      prefixIcon: Icon(Icons.health_and_safety_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate()) return;
                        if (SesionUsuario.id == null) return;

                        final idMascota = int.tryParse(
                          mascota['id'].toString(),
                        );

                        if (idMascota == null) {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No se encontró el ID de la mascota',
                              ),
                            ),
                          );
                          return;
                        }

                        final mascotaActualizada = MascotaModel(
                          id: idMascota,
                          idUsuario: SesionUsuario.id!,
                          nombre: nombreCtrl.text.trim(),
                          especie: especie,
                          raza: razaCtrl.text.trim(),
                          edad: '${edadCtrl.text.trim()} años',
                          peso: '${pesoCtrl.text.trim()} kg',
                          alergias: alergiasCtrl.text.trim().isEmpty
                              ? 'Ninguna conocida'
                              : alergiasCtrl.text.trim(),
                        );

                        final ok = await ApiService.actualizarMascota(
                          idMascota,
                          mascotaActualizada,
                        );

                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);

                        if (ok) {
                          await _cargarMascotas();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text(
                                  'Mascota actualizada correctamente',
                                ),
                                backgroundColor: Color(0xFF0B6E5C),
                              ),
                            );
                          }
                        } else {
                          ScaffoldMessenger.of(context).showSnackBar(
                            const SnackBar(
                              content: Text(
                                'No se pudo actualizar la mascota',
                              ),
                            ),
                          );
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
  }

  Future<void> _eliminarMascota(Map<String, dynamic> mascota) async {
    final confirmar = await showDialog(
      context: context,
      builder: (ctx) => AlertDialog(
        title: const Text('Eliminar mascota'),
        content: Text(
          '¿Estás segura de que deseas eliminar a ${mascota['nombre']}?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(ctx, false),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(ctx, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );

    if (confirmar != true) return;

    final idMascota = int.tryParse(mascota['id'].toString());

    if (idMascota == null) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se encontró el ID de la mascota'),
        ),
      );
      return;
    }

    final ok = await ApiService.eliminarMascota(idMascota);

    if (!mounted) return;

    if (ok) {
      await _cargarMascotas();
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Mascota eliminada correctamente'),
          backgroundColor: Color(0xFF0B6E5C),
        ),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('No se pudo eliminar la mascota'),
        ),
      );
    }
  }

  void _abrirModalNuevaMascota() {
    final formKey = GlobalKey<FormState>();
    final nombreCtrl = TextEditingController();
    final razaCtrl = TextEditingController();
    final edadCtrl = TextEditingController();
    final pesoCtrl = TextEditingController();
    final alergiasCtrl = TextEditingController();
    String especie = 'Canino';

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
                    'Registrar Nueva Mascota',
                    style: TextStyle(fontSize: 20, fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 14),
                  SegmentedButton<String>(
                    segments: const [
                      ButtonSegment(
                        value: 'Canino',
                        label: Text('Perro'),
                        icon: Icon(Icons.pets),
                      ),
                      ButtonSegment(
                        value: 'Felino',
                        label: Text('Gato'),
                        icon: Icon(Icons.cruelty_free),
                      ),
                    ],
                    selected: {especie},
                    onSelectionChanged: (v) =>
                        setModalState(() => especie = v.first),
                  ),
                  const SizedBox(height: 14),
                  TextFormField(
                    controller: nombreCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Nombre de tu peludo *',
                      prefixIcon: Icon(Icons.badge_outlined),
                    ),
                    validator: (v) => (v == null || v.trim().isEmpty)
                        ? 'Ingresa el nombre'
                        : null,
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: razaCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Raza *',
                      hintText: 'Ej. Golden R.',
                      prefixIcon: Icon(Icons.pets_outlined),
                    ),
                    validator: (v) =>
                        (v == null || v.trim().isEmpty) ? 'Ingresa la raza' : null,
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: TextFormField(
                          controller: edadCtrl,
                          keyboardType: TextInputType.number,
                          inputFormatters: [
                            FilteringTextInputFormatter.digitsOnly,
                            LengthLimitingTextInputFormatter(2),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Edad (años) *',
                            hintText: 'Ej. 2',
                            suffixText: 'años',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Requerida';
                            }
                            final n = int.tryParse(v.trim());
                            if (n == null || n < 0) return 'Inválida';
                            return null;
                          },
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: TextFormField(
                          controller: pesoCtrl,
                          keyboardType: const TextInputType.numberWithOptions(
                            decimal: true,
                          ),
                          inputFormatters: [
                            FilteringTextInputFormatter.allow(
                              RegExp(r'^\d*\.?\d{0,2}'),
                            ),
                          ],
                          decoration: const InputDecoration(
                            labelText: 'Peso (kg) *',
                            hintText: 'Ej. 12.5',
                            suffixText: 'kg',
                          ),
                          validator: (v) {
                            if (v == null || v.trim().isEmpty) {
                              return 'Requerido';
                            }
                            final p = double.tryParse(v.trim());
                            if (p == null || p <= 0) return 'Inválido';
                            return null;
                          },
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  TextFormField(
                    controller: alergiasCtrl,
                    decoration: const InputDecoration(
                      labelText: 'Alergias o alerta médica (opcional)',
                      hintText: 'Ej. Ninguna conocida',
                      prefixIcon: Icon(Icons.health_and_safety_outlined),
                    ),
                  ),
                  const SizedBox(height: 18),
                  SizedBox(
                    height: 48,
                    child: ElevatedButton(
                      onPressed: () async {
                        if (!formKey.currentState!.validate() ||
                            SesionUsuario.id == null) {
                          return;
                        }
                        final ok = await ApiService.registrarMascota(
                          idUsuario: SesionUsuario.id!,
                          nombre: nombreCtrl.text.trim(),
                          especie: especie,
                          raza: razaCtrl.text.trim(),
                          edad: '${edadCtrl.text.trim()} años',
                          peso: '${pesoCtrl.text.trim()} kg',
                          alergias: alergiasCtrl.text.trim(),
                        );
                        if (!ctx.mounted) return;
                        Navigator.pop(ctx);
                        if (ok) {
                          _cargarMascotas();
                          if (mounted) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('Mascota registrada con éxito'),
                                backgroundColor: Color(0xFF0B6E5C),
                              ),
                            );
                          }
                        }
                      },
                      child: const Text(
                        'Guardar Expediente',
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

  Widget _buildSubTabChip(int index, IconData icon, String label) {
    const primaryColor = Color(0xFF0B6E5C);
    final activo = _subTabSeleccionado == index;
    return Expanded(
      child: GestureDetector(
        onTap: () => setState(() => _subTabSeleccionado = index),
        child: Container(
          padding: const EdgeInsets.symmetric(vertical: 10),
          decoration: BoxDecoration(
            color: activo ? Colors.white : Colors.transparent,
            borderRadius: BorderRadius.circular(12),
            boxShadow: activo
                ? [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.05),
                      blurRadius: 6,
                      offset: const Offset(0, 2),
                    ),
                  ]
                : null,
          ),
          child: Column(
            children: [
              Icon(
                icon,
                size: 18,
                color: activo ? primaryColor : Colors.black45,
              ),
              const SizedBox(height: 4),
              Text(
                label,
                style: TextStyle(
                  fontSize: 11,
                  fontWeight: activo ? FontWeight.bold : FontWeight.w500,
                  color: activo ? primaryColor : Colors.black54,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    const primaryColor = Color(0xFF0B6E5C);

    return Scaffold(
      appBar: PawHeader(
        subtitulo: 'PAW PORTAL PARENTS',
        titulo: 'Mis Mascotas',
        actions: [
          IconButton(
            onPressed: _abrirModalNuevaMascota,
            icon: const Icon(Icons.add_circle, color: Colors.white, size: 28),
            tooltip: 'Agregar mascota',
          ),
        ],
      ),
      body: _isLoading
          ? const Center(child: CircularProgressIndicator())
          : _mascotas.isEmpty
              ? Center(
                  child: Padding(
                    padding: const EdgeInsets.all(28),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Container(
                          padding: const EdgeInsets.all(20),
                          decoration: BoxDecoration(
                            color: const Color(0xFFDFF5EF),
                            borderRadius: BorderRadius.circular(24),
                          ),
                          child: const Icon(
                            Icons.pets,
                            size: 48,
                            color: primaryColor,
                          ),
                        ),
                        const SizedBox(height: 16),
                        const Text(
                          'Aún no tienes mascotas registradas',
                          style: TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 6),
                        const Text(
                          'Crea la ficha clínica de tu mascota para llevar el control de sus vacunas, peso y citas.',
                          style: TextStyle(color: Colors.black54, fontSize: 13),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 20),
                        ElevatedButton.icon(
                          onPressed: _abrirModalNuevaMascota,
                          icon: const Icon(Icons.add),
                          label: const Text('Registrar mi primera mascota'),
                        ),
                      ],
                    ),
                  ),
                )
              : SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Expanded(
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Row(
                                children: [
                                  ...List.generate(_mascotas.length, (index) {
                                    final m = _mascotas[index];
                                    final activo = index == _indiceSeleccionado;
                                    return Padding(
                                      padding: const EdgeInsets.only(right: 8),
                                      child: ChoiceChip(
                                        avatar: Icon(
                                          Icons.pets,
                                          size: 16,
                                          color: activo
                                              ? Colors.white
                                              : primaryColor,
                                        ),
                                        label: Text(
                                          m['nombre'],
                                          style: TextStyle(
                                            fontWeight: FontWeight.bold,
                                            color: activo
                                                ? Colors.white
                                                : const Color(0xFF0F172A),
                                          ),
                                        ),
                                        selected: activo,
                                        selectedColor: primaryColor,
                                        backgroundColor: Colors.white,
                                        onSelected: (_) => setState(
                                          () => _indiceSeleccionado = index,
                                        ),
                                      ),
                                    );
                                  }),
                                  ActionChip(
                                    avatar: const Icon(
                                      Icons.add,
                                      size: 16,
                                      color: primaryColor,
                                    ),
                                    label: const Text(
                                      '+',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    backgroundColor: Colors.white,
                                    onPressed: _abrirModalNuevaMascota,
                                  ),
                                ],
                              ),
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 8,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: const Color(0xFFE0F2FE),
                              borderRadius: BorderRadius.circular(8),
                            ),
                            child: const Text(
                              'EXPEDIENTE\nOFICIAL',
                              textAlign: TextAlign.center,
                              style: TextStyle(
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                                color: Color(0xFF0369A1),
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 16),
                      Builder(
                        builder: (context) {
                          final actual = _mascotas[_indiceSeleccionado];
                          final tieneAlergia =
                              (actual['alergias'] ?? 'Ninguna conocida') !=
                                      'Ninguna conocida' &&
                                  (actual['alergias'] ?? '')
                                          .toString()
                                          .toLowerCase() !=
                                      'ninguna';

                          return Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              TarjetaClinica(
                                child: Column(
                                  children: [
                                    Row(
                                      children: [
                                        Container(
                                          width: 64,
                                          height: 64,
                                          decoration: BoxDecoration(
                                            color: const Color(0xFFDFF5EF),
                                            borderRadius: BorderRadius.circular(
                                              16,
                                            ),
                                          ),
                                          child: const Icon(
                                            Icons.pets,
                                            size: 32,
                                            color: primaryColor,
                                          ),
                                        ),
                                        const SizedBox(width: 14),
                                        Expanded(
                                          child: Column(
                                            crossAxisAlignment:
                                                CrossAxisAlignment.start,
                                            children: [
                                              Row(
                                                mainAxisAlignment:
                                                    MainAxisAlignment
                                                        .spaceBetween,
                                                children: [
                                                  Text(
                                                    actual['nombre'],
                                                    style: const TextStyle(
                                                      fontSize: 22,
                                                      fontWeight:
                                                          FontWeight.bold,
                                                    ),
                                                  ),
                                                  const EstadoBadge(
                                                    texto: '• Activo',
                                                    fondo: Color(0xFFDFF5EF),
                                                    textoColor: primaryColor,
                                                  ),
                                                ],
                                              ),
                                              const SizedBox(height: 4),
                                              Text(
                                                '${actual['raza']} • ${actual['edad']}',
                                                style: const TextStyle(
                                                  color: Colors.black54,
                                                  fontSize: 13,
                                                ),
                                              ),
                                            ],
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 16),
                                    Row(
                                      children: [
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5F8F7),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Peso Actual',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  actual['peso'],
                                                  style: const TextStyle(
                                                    fontSize: 17,
                                                    fontWeight: FontWeight.bold,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                        const SizedBox(width: 10),
                                        Expanded(
                                          child: Container(
                                            padding: const EdgeInsets.all(12),
                                            decoration: BoxDecoration(
                                              color: const Color(0xFFF5F8F7),
                                              borderRadius:
                                                  BorderRadius.circular(12),
                                            ),
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                const Text(
                                                  'Especie',
                                                  style: TextStyle(
                                                    fontSize: 11,
                                                    color: Colors.black54,
                                                  ),
                                                ),
                                                const SizedBox(height: 2),
                                                Text(
                                                  actual['especie'],
                                                  style: const TextStyle(
                                                    fontSize: 16,
                                                    fontWeight: FontWeight.bold,
                                                    color: primaryColor,
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                    const SizedBox(height: 12),
                                    Container(
                                      width: double.infinity,
                                      padding: const EdgeInsets.all(12),
                                      decoration: BoxDecoration(
                                        color: tieneAlergia
                                            ? const Color(0xFFFEE2E2)
                                            : const Color(0xFFEFFAF8),
                                        borderRadius: BorderRadius.circular(12),
                                      ),
                                      child: Row(
                                        children: [
                                          Icon(
                                            tieneAlergia
                                                ? Icons.warning_amber_rounded
                                                : Icons.verified_user_outlined,
                                            color: tieneAlergia
                                                ? const Color(0xFFB91C1C)
                                                : primaryColor,
                                          ),
                                          const SizedBox(width: 10),
                                          Expanded(
                                            child: Column(
                                              crossAxisAlignment:
                                                  CrossAxisAlignment.start,
                                              children: [
                                                Text(
                                                  tieneAlergia
                                                      ? 'ALERTA MÉDICA RELEVANTE'
                                                      : 'ESTADO CLÍNICO',
                                                  style: TextStyle(
                                                    fontSize: 10,
                                                    fontWeight: FontWeight.bold,
                                                    color: tieneAlergia
                                                        ? const Color(
                                                            0xFFB91C1C,
                                                          )
                                                        : primaryColor,
                                                  ),
                                                ),
                                                Text(
                                                  'Alergias: ${actual['alergias'] ?? 'Ninguna conocida'}',
                                                  style: TextStyle(
                                                    fontSize: 13,
                                                    fontWeight: FontWeight.w600,
                                                    color: tieneAlergia
                                                        ? const Color(
                                                            0xFF7F1D1D,
                                                          )
                                                        : const Color(
                                                            0xFF0F172A,
                                                          ),
                                                  ),
                                                ),
                                              ],
                                            ),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 14),
                              Row(
                                children: [
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () =>
                                          _abrirModalEditarMascota(
                                        Map<String, dynamic>.from(actual),
                                      ),
                                      icon: const Icon(Icons.edit_outlined),
                                      label: const Text('Editar'),
                                    ),
                                  ),
                                  const SizedBox(width: 10),
                                  Expanded(
                                    child: OutlinedButton.icon(
                                      onPressed: () => _eliminarMascota(
                                        Map<String, dynamic>.from(actual),
                                      ),
                                      icon: const Icon(Icons.delete_outline),
                                      label: const Text('Eliminar'),
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: Colors.red,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(height: 14),
                              Container(
                                padding: const EdgeInsets.all(4),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8EFEA),
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Row(
                                  children: [
                                    _buildSubTabChip(0, Icons.vaccines, 'Vacunas'),
                                    _buildSubTabChip(
                                      1,
                                      Icons.medical_services_outlined,
                                      'Visitas',
                                    ),
                                    _buildSubTabChip(
                                      2,
                                      Icons.monitor_weight_outlined,
                                      'Peso',
                                    ),
                                    _buildSubTabChip(
                                      3,
                                      Icons.description_outlined,
                                      'Recetas',
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(height: 16),
                              if (_subTabSeleccionado == 0) ...[
                                Row(
                                  mainAxisAlignment:
                                      MainAxisAlignment.spaceBetween,
                                  children: [
                                    const Text(
                                      'Plan de Inmunización',
                                      style: TextStyle(
                                        fontSize: 17,
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    const EstadoBadge(
                                      texto: 'Guía general',
                                      fondo: Color(0xFFE0F2FE),
                                      textoColor: Color(0xFF0369A1),
                                    ),
                                  ],
                                ),
                                const SizedBox(height: 6),
                                const Text(
                                  'Información general sobre las vacunas y cuidados preventivos recomendados para tu mascota.',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: Colors.black54,
                                  ),
                                ),
                                const SizedBox(height: 12),
                                ..._obtenerGuiaInmunizacion().map((item) {
                                  return Padding(
                                    padding: const EdgeInsets.only(bottom: 10),
                                    child: TarjetaClinica(
                                      child: ListTile(
                                        contentPadding: EdgeInsets.zero,
                                        leading: const CircleAvatar(
                                          backgroundColor: Color(0xFFDFF5EF),
                                          child: Icon(
                                            Icons.vaccines_outlined,
                                            color: primaryColor,
                                          ),
                                        ),
                                        title: Text(
                                          item['nombre']!,
                                          style: const TextStyle(
                                            fontWeight: FontWeight.bold,
                                            fontSize: 14,
                                          ),
                                        ),
                                        subtitle: Padding(
                                          padding: const EdgeInsets.only(top: 4),
                                          child: Text(
                                            item['descripcion']!,
                                            style: const TextStyle(
                                              fontSize: 12,
                                              color: Colors.black54,
                                            ),
                                          ),
                                        ),
                                        trailing: EstadoBadge(
                                          texto: item['frecuencia']!,
                                          fondo: const Color(0xFFDFF5EF),
                                          textoColor: primaryColor,
                                        ),
                                      ),
                                    ),
                                  );
                                }),
                              ] else if (_subTabSeleccionado == 1) ...[
                                const Text(
                                  'Revisiones Veterinarias',
                                  style: TextStyle(
                                    fontSize: 17,
                                    fontWeight: FontWeight.bold,
                                  ),
                                ),
                                const SizedBox(height: 10),
                                TarjetaClinica(
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const CircleAvatar(
                                      backgroundColor: Color(0xFFDFF5EF),
                                      child: Icon(
                                        Icons.medical_services_outlined,
                                        color: primaryColor,
                                      ),
                                    ),
                                    title: const Text(
                                      'Chequeo General Preventivo',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                        fontSize: 15,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Se recomienda una revisión física cada 6 meses para evaluar el estado general de ${actual['nombre']}.',
                                      style: const TextStyle(fontSize: 12),
                                    ),
                                  ),
                                ),
                              ] else if (_subTabSeleccionado == 2) ...[
                                TarjetaClinica(
                                  child: ListTile(
                                    contentPadding: EdgeInsets.zero,
                                    leading: const CircleAvatar(
                                      backgroundColor: Color(0xFFDFF5EF),
                                      child: Icon(
                                        Icons.monitor_weight,
                                        color: primaryColor,
                                      ),
                                    ),
                                    title: const Text(
                                      'Peso Registrado',
                                      style: TextStyle(
                                        fontWeight: FontWeight.bold,
                                      ),
                                    ),
                                    subtitle: Text(
                                      'Peso actual registrado en ficha: ${actual['peso']}',
                                    ),
                                    trailing: const Icon(
                                      Icons.monitor_weight_outlined,
                                      color: primaryColor,
                                    ),
                                  ),
                                ),
                              ] else ...[
                                const TarjetaClinica(
                                  child: Text(
                                    'Aún no hay recetas médicas registradas para esta mascota.',
                                    style: TextStyle(color: Colors.black54),
                                  ),
                                ),
                              ],
                            ],
                          );
                        },
                      ),
                    ],
                  ),
                ),
    );
  }

  List _obtenerGuiaInmunizacion() {
    return const [
      {
        'nombre': 'Vacuna Antirrábica',
        'descripcion':
            'Protección indispensable contra el virus de la rabia.',
        'frecuencia': 'Anual',
      },
      {
        'nombre': 'Vacuna Polivalente / Triple',
        'descripcion':
            'Refuerzo general contra enfermedades virales comunes.',
        'frecuencia': 'Anual',
      },
      {
        'nombre': 'Desparasitación Interna y Externa',
        'descripcion':
            'Control preventivo contra parásitos intestinales, pulgas y garrapatas.',
        'frecuencia': 'Trimestral',
      },
    ];
  }
}