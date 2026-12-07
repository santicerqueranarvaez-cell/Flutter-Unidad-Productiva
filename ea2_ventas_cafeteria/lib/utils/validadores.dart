String? validarNombre(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'El nombre es obligatorio';
  }
  if (valor.trim().length < 3) {
    return 'Debe tener mínimo 3 caracteres';
  }
  return null;
}

String? validarPrecio(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'El precio es obligatorio';
  }
  final double? precio = double.tryParse(valor.trim());
  if (precio == null || precio <= 0) {
    return 'Ingrese un precio mayor que cero';
  }
  return null;
}

String? validarStock(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'El stock es obligatorio';
  }
  final int? stock = int.tryParse(valor.trim());
  if (stock == null || stock < 0) {
    return 'Ingrese un número entero mayor o igual a cero';
  }
  return null;
}

String? validarCantidad(String? valor) {
  if (valor == null || valor.trim().isEmpty) {
    return 'La cantidad es obligatoria';
  }
  final int? cantidad = int.tryParse(valor.trim());
  if (cantidad == null || cantidad <= 0) {
    return 'Ingrese una cantidad mayor que cero';
  }
  return null;
}
