class MascotaModel {
  final int? id;
  final int idUsuario;
  final String nombre;
  final String especie;
  final String raza;
  final String edad;
  final String peso;
  final String alergias;

  MascotaModel({
    this.id,
    required this.idUsuario,
    required this.nombre,
    required this.especie,
    required this.raza,
    required this.edad,
    required this.peso,
    required this.alergias,
  });

  factory MascotaModel.fromJson(Map<String, dynamic> json) {
    return MascotaModel(
      id: json['id'] != null ? int.tryParse(json['id'].toString()) : null,
      idUsuario: int.tryParse((json['id_usuario'] ?? 0).toString()) ?? 0,
      nombre: (json['nombre'] ?? '').toString(),
      especie: (json['especie'] ?? 'Perro').toString(),
      raza: (json['raza'] ?? 'Mestizo').toString(),
      edad: (json['edad'] ?? '').toString(),
      peso: (json['peso'] ?? '').toString(),
      alergias: (json['alergias'] ?? 'Ninguna conocida').toString(),
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id_usuario': idUsuario,
      'nombre': nombre,
      'especie': especie,
      'raza': raza,
      'edad': edad,
      'peso': peso,
      'alergias': alergias.isEmpty ? 'Ninguna conocida' : alergias,
    };
  }
}