class CitaModel {
  final int? id;
  final String mascota;
  final String responsable;
  final String telefono;
  final String fecha;
  final String hora;
  final String servicio;
  final String estado;

  CitaModel({
    this.id,
    required this.mascota,
    required this.responsable,
    required this.telefono,
    required this.fecha,
    required this.hora,
    required this.servicio,
    this.estado = 'por_confirmar',
  });

  factory CitaModel.fromJson(Map<String, dynamic> json) {
    final fechaCruda = (json['fecha'] ?? '').toString();
    final fechaLimpia = fechaCruda.contains('T')
        ? fechaCruda.split('T').first
        : fechaCruda;

    return CitaModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      mascota: (json['mascota'] ?? '').toString(),
      responsable: (json['responsable'] ?? '').toString(),
      telefono: (json['telefono'] ?? '').toString(),
      fecha: fechaLimpia,
      hora: (json['hora'] ?? '').toString(),
      servicio: (json['servicio'] ?? 'Consulta General').toString(),
      estado: (json['estado'] ?? 'por_confirmar').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'mascota': mascota,
      'responsable': responsable,
      'telefono': telefono,
      'fecha': fecha,
      'hora': hora,
      'servicio': servicio,
      'estado': estado,
    };
  }
}