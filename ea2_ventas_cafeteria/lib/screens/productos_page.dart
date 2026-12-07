import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../database/database_helper.dart';
import '../models/producto.dart';
import '../providers/producto_provider.dart';
import '../utils/formatos.dart';
import '../widgets/etiqueta_stock.dart';
import 'producto_form_page.dart';

class ProductosPage extends StatefulWidget {
  const ProductosPage({super.key});

  @override
  State<ProductosPage> createState() => _ProductosPageState();
}

class _ProductosPageState extends State<ProductosPage> {
  final _busquedaController = TextEditingController();

  final List<String> _categorias = [
    'Todas',
    'Bebidas calientes',
    'Bebidas frías',
    'Snacks',
  ];
  String _categoriaSeleccionada = 'Todas';

  @override
  void dispose() {
    _busquedaController.dispose();
    super.dispose();
  }

  void _recargar() {
    context.read<ProductoProvider>().cargarProductos(
          filtro: _busquedaController.text.trim(),
        );
  }

  Future<void> _abrirFormulario(Producto? producto) async {
    final bool? guardado = await Navigator.push<bool>(
      context,
      MaterialPageRoute(
        builder: (context) => ProductoFormPage(producto: producto),
      ),
    );

    if (!mounted) return;

    if (guardado == true) {
      _recargar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto guardado')),
      );
    }
  }

  Future<void> _eliminarProducto(Producto producto) async {
    final ProductoProvider provider = context.read<ProductoProvider>();

    final bool? confirmar = await showDialog<bool>(
      context: context,
      builder: (context) {
        return AlertDialog(
          title: const Text('Eliminar producto'),
          content: Text('¿Desea eliminar "${producto.nombre}"?'),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(context, false);
              },
              child: const Text('Cancelar'),
            ),
            TextButton(
              onPressed: () {
                Navigator.pop(context, true);
              },
              child: const Text('Eliminar'),
            ),
          ],
        );
      },
    );

    if (confirmar != true) return;

    final int totalVentas =
        await DatabaseHelper.contarVentasProducto(producto.id!);

    if (!mounted) return;

    if (totalVentas > 0) {
      final bool? inactivar = await showDialog<bool>(
        context: context,
        builder: (context) {
          return AlertDialog(
            title: const Text('No se puede eliminar'),
            content: Text(
              '"${producto.nombre}" tiene $totalVentas venta(s) '
              'registrada(s), por eso no se puede eliminar. '
              '¿Desea marcarlo como inactivo?',
            ),
            actions: [
              TextButton(
                onPressed: () {
                  Navigator.pop(context, false);
                },
                child: const Text('Cancelar'),
              ),
              TextButton(
                onPressed: () {
                  Navigator.pop(context, true);
                },
                child: const Text('Marcar inactivo'),
              ),
            ],
          );
        },
      );

      if (inactivar != true) return;

      final Producto inactivo = Producto(
        id: producto.id,
        nombre: producto.nombre,
        categoria: producto.categoria,
        precio: producto.precio,
        stock: producto.stock,
        unidadMedida: producto.unidadMedida,
        activo: false,
      );

      await provider.actualizarProducto(inactivo);

      if (!mounted) return;

      _recargar();
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Producto marcado como inactivo')),
      );
      return;
    }

    await provider.eliminarProducto(producto.id!);

    if (!mounted) return;

    _recargar();
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Producto eliminado')),
    );
  }

  @override
  Widget build(BuildContext context) {
    final ProductoProvider provider = context.watch<ProductoProvider>();

    final List<Producto> productos = [];
    for (final Producto p in provider.productos) {
      if (_categoriaSeleccionada == 'Todas' ||
          p.categoria == _categoriaSeleccionada) {
        productos.add(p);
      }
    }

    Widget contenido;
    if (provider.cargando) {
      contenido = const Center(child: CircularProgressIndicator());
    } else if (productos.isEmpty) {
      contenido = const Center(child: Text('No hay productos'));
    } else {
      contenido = ListView.builder(
        itemCount: productos.length,
        itemBuilder: (context, index) {
          final Producto producto = productos[index];

          String titulo = producto.nombre;
          if (!producto.activo) {
            titulo = '$titulo (inactivo)';
          }

          return Card(
            margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
            child: ListTile(
              onTap: () {
                _abrirFormulario(producto);
              },
              title: Text(titulo),
              subtitle: Text(
                '${producto.categoria}\n'
                '${formatoPesos(producto.precio)} · '
                'Stock: ${producto.stock} ${producto.unidadMedida}',
              ),
              isThreeLine: true,
              trailing: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  EtiquetaStock(stock: producto.stock),
                  IconButton(
                    icon: const Icon(Icons.delete),
                    tooltip: 'Eliminar',
                    onPressed: () {
                      _eliminarProducto(producto);
                    },
                  ),
                ],
              ),
            ),
          );
        },
      );
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: Column(
        children: [
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 12, 12, 0),
            child: TextField(
              controller: _busquedaController,
              decoration: const InputDecoration(
                labelText: 'Buscar producto',
                prefixIcon: Icon(Icons.search),
                border: OutlineInputBorder(),
              ),
              onChanged: (texto) {
                _recargar();
              },
            ),
          ),
          Padding(
            padding: const EdgeInsets.all(12),
            child: Wrap(
              spacing: 8,
              children: _categorias.map((categoria) {
                return ChoiceChip(
                  label: Text(categoria),
                  selected: _categoriaSeleccionada == categoria,
                  onSelected: (seleccionado) {
                    setState(() {
                      _categoriaSeleccionada = categoria;
                    });
                  },
                );
              }).toList(),
            ),
          ),
          Expanded(child: contenido),
        ],
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          _abrirFormulario(null);
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}