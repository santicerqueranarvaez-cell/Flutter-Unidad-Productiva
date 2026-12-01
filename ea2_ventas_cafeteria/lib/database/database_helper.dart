import 'package:path/path.dart';
import 'package:sqflite/sqflite.dart';

import '../models/producto.dart';
import '../models/venta.dart';

class DatabaseHelper {
  static Database? _db;

  static Future<Database> obtenerBaseDatos() async {
    if (_db != null) return _db!;

    final String ruta = join(await getDatabasesPath(), 'ventas.db');

    _db = await openDatabase(
      ruta,
      version: 1,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
      onCreate: (db, version) async {
        await db.execute('''
          CREATE TABLE productos(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            nombre TEXT NOT NULL UNIQUE,
            categoria TEXT NOT NULL,
            precio REAL NOT NULL CHECK (precio > 0),
            stock INTEGER NOT NULL CHECK (stock >= 0),
            unidad_medida TEXT NOT NULL,
            activo INTEGER NOT NULL DEFAULT 1
          )
        ''');
        await db.execute('''
          CREATE TABLE ventas(
            id INTEGER PRIMARY KEY AUTOINCREMENT,
            producto_id INTEGER NOT NULL,
            cantidad INTEGER NOT NULL CHECK (cantidad > 0),
            precio_unitario REAL NOT NULL,
            total REAL NOT NULL,
            medio_pago TEXT NOT NULL,
            fecha TEXT NOT NULL,
            FOREIGN KEY (producto_id) REFERENCES productos(id)
          )
        ''');
      },
    );
    return _db!;
  }

  static Future<int> insertarProducto(Producto p) async {
    final Database db = await obtenerBaseDatos();
    return db.insert('productos', p.toMap());
  }

  static Future<List<Producto>> obtenerProductos({
    String filtro = '',
  }) async {
    final Database db = await obtenerBaseDatos();
    final List<Map<String, dynamic>> registros = await db.query(
      'productos',
      where: 'nombre LIKE ?',
      whereArgs: ['%$filtro%'],
      orderBy: 'nombre',
    );
    return registros.map((r) => Producto.fromMap(r)).toList();
  }

  static Future<int> actualizarProducto(Producto p) async {
    final Database db = await obtenerBaseDatos();
    return db.update(
      'productos',
      p.toMap(),
      where: 'id = ?',
      whereArgs: [p.id],
    );
  }

  static Future<int> contarVentasProducto(int id) async {
    final Database db = await obtenerBaseDatos();
    final List<Map<String, dynamic>> res = await db.rawQuery(
      'SELECT COUNT(*) FROM ventas WHERE producto_id = ?',
      [id],
    );
    return Sqflite.firstIntValue(res) ?? 0;
  }

  static Future<int> eliminarProducto(int id) async {
    final Database db = await obtenerBaseDatos();
    return db.delete('productos', where: 'id = ?', whereArgs: [id]);
  }

  static Future<List<Producto>> obtenerProductosParaVenta() async {
    final Database db = await obtenerBaseDatos();
    final List<Map<String, dynamic>> registros = await db.query(
      'productos',
      where: 'activo = 1 AND stock > 0',
      orderBy: 'nombre',
    );
    return registros.map((r) => Producto.fromMap(r)).toList();
  }

  static Future<void> registrarVenta(Venta venta) async {
    final Database db = await obtenerBaseDatos();
    await db.transaction((txn) async {
      final List<Map<String, dynamic>> filas = await txn.query(
        'productos',
        columns: ['stock'],
        where: 'id = ?',
        whereArgs: [venta.productoId],
      );
      if (filas.isEmpty) {
        throw Exception('El producto no existe');
      }
      final int stock = filas.first['stock'] as int;
      if (venta.cantidad > stock) {
        throw Exception('Stock insuficiente: hay $stock disponibles');
      }
      await txn.insert('ventas', venta.toMap());
      await txn.rawUpdate(
        'UPDATE productos SET stock = stock - ? WHERE id = ?',
        [venta.cantidad, venta.productoId],
      );
    });
  }

  static Future<List<Map<String, dynamic>>>
      obtenerHistorialVentas() async {
    final Database db = await obtenerBaseDatos();
    return db.rawQuery('''
      SELECT v.id, v.cantidad, v.total, v.medio_pago, v.fecha,
             p.nombre AS producto
      FROM ventas v
      INNER JOIN productos p ON p.id = v.producto_id
      ORDER BY v.fecha DESC, v.id DESC
    ''');
  }

  static Future<double> totalVendidoEnFecha(String fecha) async {
    final Database db = await obtenerBaseDatos();
    final List<Map<String, dynamic>> res = await db.rawQuery(
      'SELECT SUM(total) AS total FROM ventas WHERE fecha = ?',
      [fecha],
    );
    return (res.first['total'] as num?)?.toDouble() ?? 0;
  }
}