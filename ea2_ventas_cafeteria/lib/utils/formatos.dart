import 'package:intl/intl.dart';

String formatoPesos(double valor) {
  return '\$ ${NumberFormat('#,##0', 'es').format(valor)}';
}

String fechaHoy() {
  final DateTime ahora = DateTime.now();
  final String mes = ahora.month.toString().padLeft(2, '0');
  final String dia = ahora.day.toString().padLeft(2, '0');
  return '${ahora.year}-$mes-$dia';
}
