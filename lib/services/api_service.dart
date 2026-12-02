

import 'dart:convert';
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:http/http.dart' as http;

class ApiService {
  static String get baseUrl => kIsWeb
      ? 'http://localhost:3000/api'
      : 'http://10.0.2.2:3000/api';







  // 1. Iniciar Sesión (POST /api/login)
  static Future login(String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/login'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'email': email,
        'password_hash': password,
      }),
    );

    if (response.statusCode == 200) {
      final data = jsonDecode(response.body);
      return data['usuario'];
    }
    return null;
  }

  // 2. Registrar Cliente (POST /api/usuarios)
  static Future<bool> registrarUsuario(String nombre, String email, String password) async {
    final response = await http.post(
      Uri.parse('$baseUrl/usuarios'),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode({
        'nombre': nombre,
        'email': email,
        'password_hash': password,
        'rol': 'cliente',
      }),
    );
    return response.statusCode == 201;
  }

static Future<List<dynamic>> obtenerCitas() async {
    try {
      final res = await http.get(Uri.parse('$baseUrl/citas'));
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
    } catch (e) {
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
    final response = await http.post(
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
    );
    return response.statusCode == 201;
  }
  // 5. Obtener Mascotas del cliente activo (GET /api/mascotas/:id_usuario)
  static Future<List<dynamic>> obtenerMascotas(int idUsuario) async {
    final response = await http.get(Uri.parse('$baseUrl/mascotas/$idUsuario'));
    if (response.statusCode == 200) {
      return jsonDecode(response.body);
    }
    return [];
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
    final response = await http.post(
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
    );
    return response.statusCode == 201;
  }
}

