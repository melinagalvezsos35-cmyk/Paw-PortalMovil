
class SesionUsuario {
  static int? id;
  static String? nombre;
  static String? email;
  static String? rol;
  static String? telefono;
  static String? telefonoSecundario;

  static void iniciarSesion({
    required int idUsuario,
    required String nombreUsuario,
    required String emailUsuario,
    String rolUsuario = 'cliente',
    String? telefonoUsuario,
    String? telefonoSecundarioUsuario,
  }) {
    id = idUsuario;
    nombre = nombreUsuario;
    email = emailUsuario;
    rol = rolUsuario;
    if (telefonoUsuario != null && telefonoUsuario.trim().isNotEmpty) {
      telefono = telefonoUsuario.trim();
    }
    if (telefonoSecundarioUsuario != null &&
        telefonoSecundarioUsuario.trim().isNotEmpty) {
      telefonoSecundario = telefonoSecundarioUsuario.trim();
    }
  }

  static void actualizarPerfil({
    String? nombreUsuario,
    String? emailUsuario,
    String? telefonoUsuario,
    String? telefonoSecundarioUsuario,
  }) {
    if (nombreUsuario != null && nombreUsuario.trim().isNotEmpty) {
      nombre = nombreUsuario.trim();
    }
    if (emailUsuario != null && emailUsuario.trim().isNotEmpty) {
      email = emailUsuario.trim();
    }
    if (telefonoUsuario != null) {
      telefono = telefonoUsuario.trim();
    }
    if (telefonoSecundarioUsuario != null) {
      telefonoSecundario = telefonoSecundarioUsuario.trim();
    }
  }

  static void cerrarSesion() {
    id = null;
    nombre = null;
    email = null;
    rol = null;
    telefono = null;
    telefonoSecundario = null;
  }
}