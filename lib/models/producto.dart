class Producto {
  final int? id;
  final String nombre;
  final double precio;
  final int cantidad;
  final String fecha;

  Producto({
    this.id,
    required this.nombre,
    required this.precio,
    required this.cantidad,
    required this.fecha,
  });

  double get subtotal => precio * cantidad;

  Map<String, dynamic> toMap() => {
    'id': id,
    'nombre': nombre,
    'precio': precio,
    'cantidad': cantidad,
    'fecha': fecha,
  };

  factory Producto.fromMap(Map<String, dynamic> map) => Producto(
    id: map['id'],
    nombre: map['nombre'],
    precio: map['precio'],
    cantidad: map['cantidad'],
    fecha: map['fecha'],
  );
}