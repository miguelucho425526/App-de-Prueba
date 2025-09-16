// lib/fondo_widget.dart
import 'package:flutter/material.dart';

class FondoWidget extends StatelessWidget {
  final Widget child;
  const FondoWidget({Key? key, required this.child}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Container(
      // Degradado suave (ajusta colores si quieres)
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            Color(0xFFB3E5FC), // azul claro
            Color(0xFFE1BEE7), // lila claro
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
      ),
      // Permite que el contenido escrolee si hace falta
      child: SafeArea(child: child),
    );
  }
}
