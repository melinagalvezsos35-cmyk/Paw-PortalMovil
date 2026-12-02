
import 'dart:async';
import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;
import '../models/cita_model.dart';
import '../models/mascota_model.dart';

class ApiService {
  static String get baseUrl => kIsWeb
      ? 'http://localhost:3000/api'
      : 'http://10.0.2.2:3000/api';

  static const Duration _timeout = Duration(seconds: 10);

  // 1. Iniciar Sesión (POST /api/login)
  static Future? login(String email, String password) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/login'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'email': email,
              'password_hash': password,
            }),
          )
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final data = jsonDecode(response.body);
        return data['usuario'] != null
            ? Map<String, dynamic>.from(data['usuario'])
            : null;
      }
      return null;
    } catch (_) {
      return null;
    }
  }

  // 2. Registrar Cliente (POST /api/usuarios)
  static Future<bool> registrarUsuario(
    String nombre,
    String email,
    String password,
  ) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/usuarios'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'nombre': nombre,
              'email': email,
              'password_hash': password,
              'rol': 'cliente',
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // 3A. Obtener Citas como modelos tipados (fromJson)
  static Future<List<CitaModel>> obtenerCitasModel() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/citas')).timeout(_timeout);
      if (res.statusCode == 200) {
        final List<dynamic> datos = jsonDecode(res.body);
        return datos
            .map((json) => CitaModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // 3B. Obtener Citas con fecha normal YYYY-MM-DD (GET /api/citas)
  static Future<List<dynamic>> obtenerCitas() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/citas')).timeout(_timeout);
      if (res.statusCode == 200) {
        final List<dynamic> datos = jsonDecode(res.body);
        return datos.map((cita) {
          final mapa = Map<String, dynamic>.from(cita);
          if (mapa['fecha'] != null) {
            mapa['fecha'] = mapa['fecha'].toString().split('T').first;
          }
          return mapa;
        }).toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // 4. Agendar Cita desde el celular (POST /api/citas)
  static Future<bool> agendarCita({
    required String mascota,
    required String responsable,
    required String telefono,
    required String fecha,
    required String hora,
    required String servicio,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/citas'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'mascota': mascota,
              'responsable': responsable,
              'telefono_principal': telefono,
              'telefono_secundario': '',
              'fecha': fecha,
              'hora': hora,
              'servicio': servicio,
              'empleado_asignado': 'Por asignar',
              'dejo_ine': false,
              'servicio_pagado': false,
              'estado': 'por_confirmar',
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // 4B. Actualizar Cita (PUT /api/citas/:id)
  static Future<bool> actualizarCita(int idCita, Map<String, dynamic> datos) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/citas/$idCita'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(datos),
          )
          .timeout(_timeout);

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // 4C. Cancelar / Eliminar Cita (DELETE /api/citas/:id)
  static Future<bool> eliminarCita(int idCita) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/citas/$idCita'))
          .timeout(_timeout);

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }

  // 5A. Obtener Mascotas como modelos tipados (fromJson)
  static Future<List<MascotaModel>> obtenerMascotasModel(int idUsuario) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/mascotas/$idUsuario'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        final List<dynamic> datos = jsonDecode(response.body);
        return datos
            .map((json) => MascotaModel.fromJson(Map<String, dynamic>.from(json)))
            .toList();
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // 5B. Obtener Mascotas del cliente activo (GET /api/mascotas/:id_usuario)
  static Future<List<dynamic>> obtenerMascotas(int idUsuario) async {
    try {
      final response = await http
          .get(Uri.parse('$baseUrl/mascotas/$idUsuario'))
          .timeout(_timeout);

      if (response.statusCode == 200) {
        return jsonDecode(response.body);
      }
      return [];
    } catch (_) {
      return [];
    }
  }

  // 6. Registrar Mascota (POST /api/mascotas)
  static Future<bool> registrarMascota({
    required int idUsuario,
    required String nombre,
    required String especie,
    required String raza,
    required String edad,
    required String peso,
    required String alergias,
  }) async {
    try {
      final response = await http
          .post(
            Uri.parse('$baseUrl/mascotas'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode({
              'id_usuario': idUsuario,
              'nombre': nombre,
              'especie': especie,
              'raza': raza,
              'edad': edad,
              'peso': peso,
              'alergias': alergias.isEmpty ? 'Ninguna conocida' : alergias,
            }),
          )
          .timeout(_timeout);

      return response.statusCode == 200 || response.statusCode == 201;
    } catch (_) {
      return false;
    }
  }

  // 6B. Actualizar Mascota (PUT /api/mascotas/:id)
  static Future<bool> actualizarMascota(int idMascota, MascotaModel mascota) async {
    try {
      final response = await http
          .put(
            Uri.parse('$baseUrl/mascotas/$idMascota'),
            headers: {'Content-Type': 'application/json'},
            body: jsonEncode(mascota.toJson()),
          )
          .timeout(_timeout);

      return response.statusCode == 200;
    } catch (_) {
      return false;
    }
  }

  // 6C. Eliminar Mascota (DELETE /api/mascotas/:id)
  static Future<bool> eliminarMascota(int idMascota) async {
    try {
      final response = await http
          .delete(Uri.parse('$baseUrl/mascotas/$idMascota'))
          .timeout(_timeout);

      return response.statusCode == 200 || response.statusCode == 204;
    } catch (_) {
      return false;
    }
  }
}
