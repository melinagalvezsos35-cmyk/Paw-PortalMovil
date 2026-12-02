import 'tips_favoritos.dart';

class SesionUsuario {
  static int? id;
  static String? nombre;
  static String? email;
  static String? rol;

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
    TipsManager.favoritos.value = [];
  }
}