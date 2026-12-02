import 'package:flutter/foundation.dart';

class TipWellness {
  final String id;
  final String etiqueta;
  final String titulo;
  final String descripcion;
  final String autor;

  const TipWellness({
    required this.id,
    required this.etiqueta,
    required this.titulo,
    required this.descripcion,
    required this.autor,
  });
}

class TipsManager {
  static final ValueNotifier<List<TipWellness>> favoritos =
      ValueNotifier<List<TipWellness>>([]);

  static const List<TipWellness> catalogoTips = [
    TipWellness(
      id: 'tip_dental',
      etiqueta: 'CONSEJO DEL MES',
      titulo: 'Cuidado dental: la clave para un aliento sano y longevidad',
      descripcion:
          'El sarro acumulado puede derivar en problemas renales. Cepillar los dientes de tu mascota 2 veces por semana o usar premios enzimáticos reduce el sarro hasta un 70%.',
      autor: 'Por Equipo Médico Paw Portal',
    ),
    TipWellness(
      id: 'tip_hidratacion',
      etiqueta: 'NUTRICIÓN Y CLIMA',
      titulo: 'Hidratación constante en días calurosos',
      descripcion:
          'Cambia el agua de su plato al menos dos veces al día y coloca puntos frescos en casa para prevenir golpes de calor y cuidar su función renal.',
      autor: 'Por Dra. Sofía Méndez • Veterinaria',
    ),
    TipWellness(
      id: 'tip_paseos',
      etiqueta: 'ACTIVIDAD FÍSICA',
      titulo: 'Paseos seguros: revisa la temperatura del pavimento',
      descripcion:
          'Antes de salir a caminar, apoya el dorso de tu mano en el suelo por 5 segundos. Si quema para ti, puede lastimar las almohadillas de tu peludo.',
      autor: 'Por Paw Portal Wellness',
    ),
    TipWellness(
      id: 'tip_desparasitacion',
      etiqueta: 'PREVENCIÓN',
      titulo: 'Desparasitación interna y externa cada 3 meses',
      descripcion:
          'Mantener su esquema trimestral evita garrapatas, pulgas y parásitos intestinales que afectan su energía y sistema inmunológico.',
      autor: 'Por Clínica Central Paw Portal',
    ),
  ];

  static bool esFavorito(String id) {
    return favoritos.value.any((t) => t.id == id);
  }

  static void alternarFavorito(TipWellness tip) {
    final listaActual = List<TipWellness>.from(favoritos.value);
    final index = listaActual.indexWhere((t) => t.id == tip.id);
    if (index >= 0) {
      listaActual.removeAt(index);
    } else {
      listaActual.add(tip);
    }
    favoritos.value = listaActual;
  }
}