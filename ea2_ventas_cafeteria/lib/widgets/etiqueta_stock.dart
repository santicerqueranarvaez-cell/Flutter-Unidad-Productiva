import 'package:flutter/material.dart';

class EtiquetaStock extends StatelessWidget {
  final int stock;

  const EtiquetaStock({super.key, required this.stock});

  @override
  Widget build(BuildContext context) {
    String texto = 'Disponible';
    Color color = Colors.green;

    if (stock == 0) {
      texto = 'Agotado';
      color = Colors.red;
    } else if (stock <= 5) {
      texto = 'Stock bajo';
      color = Colors.orange;
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.15),
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: color),
      ),
      child: Text(
        texto,
        style: TextStyle(
          color: color,
          fontWeight: FontWeight.bold,
          fontSize: 12,
        ),
      ),
    );
  }
}
