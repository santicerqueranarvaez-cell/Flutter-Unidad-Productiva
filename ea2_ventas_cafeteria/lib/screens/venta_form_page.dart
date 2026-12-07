import 'package:flutter/material.dart';

class VentaFormPage extends StatelessWidget {
  const VentaFormPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Registrar venta')),
      body: const Center(child: Text('Aquí irá el formulario de venta')),
    );
  }
}