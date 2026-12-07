import 'package:flutter/foundation.dart';

import '../database/database_helper.dart';
import '../models/venta.dart';
import '../utils/formatos.dart';
import 'producto_provider.dart';

class VentaProvider extends ChangeNotifier {
  List<Map<String, dynamic>> _historial = [];
  double _totalHoy = 0;

  List<Map<String, dynamic>> get historial => _historial;
  double get totalHoy => _totalHoy;

  Future<void> cargarHistorial() async {
    _historial = await DatabaseHelper.obtenerHistorialVentas();
    _totalHoy = await DatabaseHelper.totalVendidoEnFecha(fechaHoy());
    notifyListeners();
  }

  Future<void> registrarVenta(
    Venta venta,
    ProductoProvider productoProvider,
  ) async {
    await DatabaseHelper.registrarVenta(venta);
    await cargarHistorial();
    await productoProvider.cargarProductos();
  }
}
