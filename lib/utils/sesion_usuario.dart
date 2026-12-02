import 'tips_favoritos.dart';

class SesionUsuario {
  static int? id;
  static String? nombre;
  static String? email;
  static String? rol;

  static String? mascotaCitaPreseleccionada;
  static String? servicioCitaPreseleccionado;

  static void iniciarSesion({
    required int id,
    required String nombre,
    required String email,
    String rol = 'cliente',
  }) {
    SesionUsuario.id = id;
    SesionUsuario.nombre = nombre;
    SesionUsuario.email = email;
    SesionUsuario.rol = rol;
  }

  static void cerrarSesion() {
    id = null;
    nombre = null;
    email = null;
    rol = null;
    mascotaCitaPreseleccionada = null;
    servicioCitaPreseleccionado = null;
    TipsManager.favoritos.value = [];
  }
}