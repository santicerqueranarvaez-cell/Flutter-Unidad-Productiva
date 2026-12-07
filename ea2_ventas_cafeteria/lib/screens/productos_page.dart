import 'package:flutter/material.dart';

import 'producto_form_page.dart';

class ProductosPage extends StatelessWidget {
  const ProductosPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Productos')),
      body: const Center(child: Text('Aquí irá la lista de productos')),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          Navigator.push(
            context,
            MaterialPageRoute(
              builder: (context) => const ProductoFormPage(),
            ),
          );
        },
        child: const Icon(Icons.add),
      ),
    );
  }
}