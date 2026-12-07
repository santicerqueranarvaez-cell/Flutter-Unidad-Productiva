import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../utils/validadores.dart';

class ProductoFormPage extends StatefulWidget {
  final Producto? producto;

  const ProductoFormPage({super.key, this.producto});

  @override
  State<ProductoFormPage> createState() => _ProductoFormPageState();
}

class _ProductoFormPageState extends State<ProductoFormPage> {
  final _formKey = GlobalKey<FormState>();
  final _nombreController = TextEditingController();
  final _precioController = TextEditingController();
  final _stockController = TextEditingController();

  final List<String> _categorias = [
    'Bebidas calientes',
    'Bebidas frías',
    'Snacks',
  ];
  final List<String> _unidades = [
    'unidad',
    'kg',
    'libra',
    'litro',
    'paquete',
  ];

  String? _categoria;
  String? _unidad;
  bool _activo = true;

  @override
  void initState() {
    super.initState();
    final Producto? p = widget.producto;
    if (p != null) {
      _nombreController.text = p.nombre;
      _precioController.text = p.precio.toStringAsFixed(0);
      _stockController.text = p.stock.toString();
      _categoria = p.categoria;
      _unidad = p.unidadMedida;
      _activo = p.activo;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _precioController.dispose();
    _stockController.dispose();
    super.dispose();
  }

  Future<void> _guardarProducto() async {
    if (!_formKey.currentState!.validate()) {
      return;
    }

    final Producto producto = Producto(
      id: widget.producto?.id,
      nombre: _nombreController.text.trim(),
      categoria: _categoria!,
      precio: double.parse(_precioController.text.trim()),
      stock: int.parse(_stockController.text.trim()),
      unidadMedida: _unidad!,
      activo: _activo,
    );

    final ProductoProvider provider = context.read<ProductoProvider>();

    try {
      if (widget.producto == null) {
        await provider.agregarProducto(producto);
      } else {
        await provider.actualizarProducto(producto);
      }
    } on DatabaseException catch (e) {
      if (!mounted) return;
      if (e.isUniqueConstraintError()) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Ya existe un producto con ese nombre'),
          ),
        );
      } else {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('No se pudo guardar el producto'),
          ),
        );
      }
      return;
    }

    if (!mounted) return;
    Navigator.pop(context, true);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(
          widget.producto == null ? 'Nuevo producto' : 'Editar producto',
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              TextFormField(
                controller: _nombreController,
                maxLength: 50,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  hintText: 'Ejemplo: Tinto',
                  prefixIcon: Icon(Icons.local_cafe),
                  border: OutlineInputBorder(),
                ),
                validator: validarNombre,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _precioController,
                keyboardType: const TextInputType.numberWithOptions(
                  decimal: true,
                ),
                decoration: const InputDecoration(
                  labelText: 'Precio (pesos)',
                  hintText: 'Ejemplo: 1500',
                  prefixIcon: Icon(Icons.attach_money),
                  border: OutlineInputBorder(),
                ),
                validator: validarPrecio,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _stockController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Stock',
                  hintText: 'Ejemplo: 40',
                  prefixIcon: Icon(Icons.inventory_2),
                  border: OutlineInputBorder(),
                ),
                validator: validarStock,
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _categoria,
                decoration: const InputDecoration(
                  labelText: 'Categoría',
                  prefixIcon: Icon(Icons.category),
                  border: OutlineInputBorder(),
                ),
                items: _categorias.map((categoria) {
                  return DropdownMenuItem(
                    value: categoria,
                    child: Text(categoria),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _categoria = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Seleccione una categoría';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              DropdownButtonFormField<String>(
                initialValue: _unidad,
                decoration: const InputDecoration(
                  labelText: 'Unidad de medida',
                  prefixIcon: Icon(Icons.straighten),
                  border: OutlineInputBorder(),
                ),
                items: _unidades.map((unidad) {
                  return DropdownMenuItem(
                    value: unidad,
                    child: Text(unidad),
                  );
                }).toList(),
                onChanged: (valor) {
                  setState(() {
                    _unidad = valor;
                  });
                },
                validator: (valor) {
                  if (valor == null) {
                    return 'Seleccione una unidad de medida';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 8),
              SwitchListTile(
                title: const Text('Producto activo'),
                value: _activo,
                onChanged: (valor) {
                  setState(() {
                    _activo = valor;
                  });
                },
              ),
              const SizedBox(height: 16),
              ElevatedButton.icon(
                onPressed: _guardarProducto,
                icon: const Icon(Icons.save),
                label: Text(
                  widget.producto == null
                      ? 'Guardar producto'
                      : 'Guardar cambios',
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}