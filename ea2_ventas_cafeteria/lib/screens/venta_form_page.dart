import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../models/venta.dart';
import '../providers/producto_provider.dart';
import '../providers/venta_provider.dart';
import '../utils/formatos.dart';
import '../utils/validadores.dart';

class VentaFormPage extends StatefulWidget {
  const VentaFormPage({super.key});

  @override
  State<VentaFormPage> createState() => _VentaFormPageState();
}

class _VentaFormPageState extends State<VentaFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _cantidadController = TextEditingController();

  final List<String> _mediosPago = [
    'Efectivo',
    'Nequi',
    'Daviplata',
    'Tarjeta',
  ];

  List<Producto> _productos = [];
  Producto? _productoSeleccionado;
  String? _medioPago;
  double _total = 0;
  bool _cargando = true;

  @override
  void initState() {
    super.initState();
    _cargarProductos();
  }

  @override
  void dispose() {
    _cantidadController.dispose();
    super.dispose();
  }

  Future<void> _cargarProductos() async {
    final List<Producto> lista =
        await DatabaseHelper.obtenerProductosParaVenta();

    if (!mounted) return;

    setState(() {
      _productos = lista;
      _cargando = false;
    });
  }

  void _calcularTotal() {
    final int? cantidad = int.tryParse(_cantidadController.text.trim());

    if (_productoSeleccionado == null || cantidad == null || cantidad <= 0) {
      _total = 0;
    } else {
      _total = cantidad * _productoSeleccionado!.precio;
    }
  }

  Future<void> _guardarVenta() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final Producto producto = _productoSeleccionado!;
    final int cantidad = int.parse(_cantidadController.text.trim());

    final Venta venta = Venta(
      productoId: producto.id!,
      cantidad: cantidad,
      precioUnitario: producto.precio,
      total: cantidad * producto.precio,
      medioPago: _medioPago!,
      fecha: fechaHoy(),
    );

    final VentaProvider ventaProvider = context.read<VentaProvider>();
    final ProductoProvider productoProvider =
        context.read<ProductoProvider>();

    try {
      await ventaProvider.registrarVenta(venta, productoProvider);
    } catch (e) {
      if (!mounted) return;
      final String mensaje = e.toString().replaceFirst('Exception: ', '');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(mensaje)),
      );
      return;
    }

    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text('Venta registrada: ${formatoPesos(venta.total)}'),
      ),
    );
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    Widget contenido;

    if (_cargando) {
      contenido = const Center(child: CircularProgressIndicator());
    } else if (_productos.isEmpty) {
      contenido = const Center(
        child: Padding(
          padding: EdgeInsets.all(20),
          child: Text(
            'No hay productos disponibles para vender '
            '(deben estar activos y con stock).',
            textAlign: TextAlign.center,
          ),
        ),
      );
    } else {
      contenido = SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              DropdownButtonFormField<Producto>(
                initialValue: _productoSeleccionado,
                isExpanded: true,
                decoration: const InputDecoration(
                  labelText: 'Producto',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
                items: _productos.map((producto) {
                  return DropdownMenuItem(
                    value: producto,
                    child: Text(
                      '${producto.nombre} - ${formatoPesos(producto.precio)} '
                      '(stock ${producto.stock})',
                      overflow: TextOverflow.ellipsis,
                    ),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _productoSeleccionado = valor;
                    _calcularTotal();
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Seleccione un producto';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _cantidadController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Cantidad',
                  hintText: 'Ejemplo: 2',
                  prefixIcon: Icon(Icons.numbers),
                  border: OutlineInputBorder(),
                ),
                onChanged: (texto) {
                  setState(() {
                    _calcularTotal();
                  });
                },
                validator: (valor) {
                  final String? error = validarCantidad(valor);
                  if (error != null) {
                    return error;
                  }
                  if (_productoSeleccionado != null) {
                    final int cantidad = int.parse(valor!.trim());
                    if (cantidad > _productoSeleccionado!.stock) {
                      return 'Stock insuficiente: hay '
                          '${_productoSeleccionado!.stock} disponibles';
                    }
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _medioPago,
                decoration: const InputDecoration(
                  labelText: 'Medio de pago',
                  prefixIcon: Icon(Icons.payments),
                  border: OutlineInputBorder(),
                ),
                items: _mediosPago.map((medio) {
                  return DropdownMenuItem(
                    value: medio,
                    child: Text(medio),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _medioPago = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Seleccione el medio de pago';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 24),
              Card(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text('Total', style: TextStyle(fontSize: 18)),
                      Text(
                        formatoPesos(_total),
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              const SizedBox(height: 24),
              ElevatedButton.icon(
                onPressed: _guardarVenta,
                icon: const Icon(Icons.save),
                label: const Text('Guardar venta'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Registrar venta')),
      body: contenido,
    );
  }
}