import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/producto_provider.dart';
import 'providers/venta_provider.dart';

void main() {
  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(
          create: (_) => ProductoProvider()..cargarProductos(),
        ),
        ChangeNotifierProvider(
          create: (_) => VentaProvider()..cargarHistorial(),
        ),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Ventas – Cafetería',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.brown,
      ),
      home: const Scaffold(
        body: Center(child: Text('Ventas – Cafetería')),
      ),
    );
  }
}