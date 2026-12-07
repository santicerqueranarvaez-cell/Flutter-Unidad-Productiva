import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/venta_provider.dart';
import '../utils/formatos.dart';

class VentasPage extends StatelessWidget {
  const VentasPage({super.key});

  @override
  Widget build(BuildContext context) {
    final VentaProvider provider = context.watch<VentaProvider>();
    final List<Map<String, dynamic>> ventas = provider.historial;

    double totalHistorial = 0;
    for (final Map<String, dynamic> venta in ventas) {
      totalHistorial = totalHistorial + (venta['total'] as num).toDouble();
    }

    Widget lista;
    if (ventas.isEmpty) {
      lista = const Center(child: Text('No hay ventas registradas'));
    } else {
      lista = ListView.builder(
        itemCount: ventas.length,
        itemBuilder: (context, index) {
          final Map<String, dynamic> venta = ventas[index];
          final double total = (venta['total'] as num).toDouble();

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              leading: CircleAvatar(child: Text('${venta['id']}')),
              title: Text('${venta['producto']}'),
              subtitle: Text(
                'Cantidad: ${venta['cantidad']} · ${venta['medio_pago']}\n'
                'Fecha: ${venta['fecha']}',
              ),
              isThreeLine: true,
              trailing: Text(
                formatoPesos(total),
                style: const TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Historial de ventas')),
      body: Column(
        children: [
          Card(
            margin: const EdgeInsets.all(12),
            child: Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Vendido hoy'),
                      Text(
                        formatoPesos(provider.totalHoy),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                  const SizedBox(height: 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total del historial'),
                      Text(
                        formatoPesos(totalHistorial),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
          Expanded(child: lista),
        ],
      ),
    );
  }
}
