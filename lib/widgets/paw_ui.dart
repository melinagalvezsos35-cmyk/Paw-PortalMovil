import 'package:flutter/material.dart';

class TarjetaClinica extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color color;

  const TarjetaClinica({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.color = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Card(
      elevation: 0,
      color: color,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(20),
        side: BorderSide(color: Colors.black.withValues(alpha: 0.05)),
      ),
      child: Padding(padding: padding, child: child),
    );
  }
}

class EstadoBadge extends StatelessWidget {
  final String texto;
  final Color fondo;
  final Color textoColor;
  final IconData? icono;

  const EstadoBadge({
    super.key,
    required this.texto,
    this.fondo = const Color(0xFFDFF5EF),
    this.textoColor = const Color(0xFF0B6E5C),
    this.icono,
  });

  @override
  Widget build(BuildContext context) {
    return Chip(
      avatar: icono != null ? Icon(icono, size: 14, color: textoColor) : null,
      label: Text(
        texto,
        style: TextStyle(
          fontSize: 11,
          fontWeight: FontWeight.bold,
          color: textoColor,
        ),
      ),
      backgroundColor: fondo,
      side: BorderSide.none,
      visualDensity: VisualDensity.compact,
      padding: const EdgeInsets.symmetric(horizontal: 4),
    );
  }
}