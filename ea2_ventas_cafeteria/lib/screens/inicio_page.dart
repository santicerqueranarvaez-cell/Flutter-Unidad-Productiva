import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../utils/formatos.dart';
import '../widgets/tarjeta_resumen.dart';
import 'productos_page.dart';
import 'venta_form_page.dart';
import 'ventas_page.dart';

class InicioPage extends StatelessWidget {
  const InicioPage({super.key});

  @override
  Widget build(BuildContext context) {
    final ProductoProvider productos = context.watch<ProductoProvider>();
    final VentaProvider ventas = context.watch<VentaProvider>();

    return Scaffold(
      appBar: AppBar(title: const Text('Ventas – Cafetería')),
      body: Padding(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            GridView.count(
              crossAxisCount: 2,
              shrinkWrap: true,
              physics: const NeverScrollableScrollPhysics(),
              crossAxisSpacing: 12,
              mainAxisSpacing: 12,
              childAspectRatio: 1.3,
              children: [
                TarjetaResumen(
                  titulo: 'Productos activos',
                  valor: '${productos.totalActivos}',
                  icono: Icons.inventory_2,
                  color: Colors.green,
                ),
                TarjetaResumen(
                  titulo: 'Stock bajo o agotado',
                  valor: '${productos.conStockBajo}',
                  icono: Icons.warning_amber,
                  color: Colors.orange,
                ),
                TarjetaResumen(
                  titulo: 'Vendido hoy',
                  valor: formatoPesos(ventas.totalHoy),
                  icono: Icons.attach_money,
                  color: Colors.brown,
                ),
              ],
            ),
            const SizedBox(height: 24),
            ElevatedButton.icon(
              onPressed: () async {
                await Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const ProductosPage(),
                  ),
                );
                if (!context.mounted) return;
                context.read<ProductoProvider>().cargarProductos();
              },
              icon: const Icon(Icons.inventory_2),
              label: const Text('Productos'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VentaFormPage(),
                  ),
                );
              },
              icon: const Icon(Icons.point_of_sale),
              label: const Text('Registrar venta'),
            ),
            const SizedBox(height: 12),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => const VentasPage(),
                  ),
                );
              },
              icon: const Icon(Icons.receipt_long),
              label: const Text('Historial de ventas'),
            ),
          ],
        ),
      ),
    );
  }
}