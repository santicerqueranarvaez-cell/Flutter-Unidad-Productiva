# Ventas – Cafetería

**Aprendiz:** [Tu nombre completo]
**Ficha:** 3410385
**Programa:** Análisis y Desarrollo de Software – SENA
**Unidad productiva asignada:** Cafetería

## Descripción
Aplicación móvil hecha con Flutter para registrar el inventario y las ventas
de una cafetería. Los datos se guardan en una base de datos local SQLite, por
lo que funciona sin conexión. Permite registrar, consultar, editar y eliminar
productos, registrar ventas que descuentan el stock y consultar el historial.

## Cómo ejecutarla
1. Abrir el emulador Android (o conectar un celular con depuración USB).
2. En la terminal, dentro de la carpeta del proyecto:

   flutter pub get
   flutter run

Nota: `sqflite` no funciona en el navegador (Chrome); se debe ejecutar en
Android.

## Requerimientos funcionales
| Código | Requerimiento | Pantalla | Estado |
|---|---|---|---|
| RF01 | Resumen de productos activos, stock bajo y vendido hoy | Inicio | Cumplido |
| RF02 | Listar productos ordenados por nombre con estado de stock | Productos | Cumplido |
| RF03 | Buscar productos por nombre | Productos | Cumplido |
| RF04 | Filtrar por categoría | Productos | Cumplido |
| RF05 | Registrar producto con validaciones | Formulario de producto | Cumplido |
| RF06 | Editar producto con el mismo formulario | Formulario de producto | Cumplido |
| RF07 | Eliminar producto con confirmación | Productos | Cumplido |
| RF08 | Registrar venta con total automático | Registrar venta | Cumplido |
| RF09 | Historial de ventas y total vendido | Historial de ventas | Cumplido |
| RF10 | Navegación entre pantallas | Todas | Cumplido |

## Bocetos
![Inicio](docs/bocetos/01_inicio.png)
![Productos](docs/bocetos/02_productos.png)
![Formulario](docs/bocetos/03_formulario.png)
![Registrar venta](docs/bocetos/04_venta.png)
![Historial](docs/bocetos/05_historial.png)

## Capturas de la aplicación
![Inicio](docs/capturas/01_inicio.png)
![Productos](docs/capturas/02_productos.png)
![Formulario de producto](docs/capturas/03_formulario_producto.png)
![Registrar venta](docs/capturas/04_registrar_venta.png)
![Historial](docs/capturas/05_historial.png)