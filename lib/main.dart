import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'db/producto.database.dart';
import 'models/producto.dart';

void main() {
  runApp(MaterialApp(home: ProductoPage(), debugShowCheckedModeBanner: false));
}

class ProductoPage extends StatefulWidget {
  @override
  State<ProductoPage> createState() => _ProductoPageState();
}

class _ProductoPageState extends State<ProductoPage> {
  List<Producto> productos = [];

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future refresh() async {
    productos = await ProductoDatabase.instance.readAll();
    setState(() {});
  }

  double calcularTotal() {
    return productos.fold(0, (sum, p) => sum + p.subtotal);
  }

  Future showProductoModal(Producto? producto) async {
    final nombreController = TextEditingController(
      text: producto?.nombre ?? '',
    );
    final precioController = TextEditingController(
      text: producto?.precio.toString() ?? '',
    );
    final cantidadController = TextEditingController(
      text: producto?.cantidad.toString() ?? '',
    );

    await showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(
          producto == null ? 'Agregar Producto' : 'Editar Producto',
        ),
        content: SingleChildScrollView(
          child: Column(
            children: [
              TextField(
                controller: nombreController,
                decoration: InputDecoration(labelText: 'Producto'),
              ),
              TextField(
                controller: precioController,
                decoration: InputDecoration(labelText: 'Precio'),
                keyboardType: TextInputType.number,
              ),
              TextField(
                controller: cantidadController,
                decoration: InputDecoration(labelText: 'Cantidad'),
                keyboardType: TextInputType.number,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text('Cancelar'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = nombreController.text;
              final precio = double.tryParse(precioController.text) ?? 0;
              final cantidad = int.tryParse(cantidadController.text) ?? 0;
              final fecha = DateFormat('yyyy-MM-dd HH:mm').format(DateTime.now());

              if (producto == null) {
                await ProductoDatabase.instance.create(
                  Producto(
                    nombre: nombre,
                    precio: precio,
                    cantidad: cantidad,
                    fecha: fecha,
                  ),
                );
              } else {
                await ProductoDatabase.instance.update(
                  Producto(
                    id: producto.id,
                    nombre: nombre,
                    precio: precio,
                    cantidad: cantidad,
                    fecha: producto.fecha,
                  ),
                );
              }

              Navigator.pop(context);
              refresh();
            },
            child: Text('Guardar'),
          ),
        ],
      ),
    );
  }

  Future deleteProducto(int id) async {
    await ProductoDatabase.instance.delete(id);
    refresh();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: Text('Productos'), centerTitle: true),
      floatingActionButton: FloatingActionButton(
        onPressed: () => showProductoModal(null),
        child: Icon(Icons.add),
      ),
      body: Column(
        children: [
          Expanded(
            child: ListView.builder(
              itemCount: productos.length,
              itemBuilder: (context, index) {
                final p = productos[index];
                return ListTile(
                  title: Text(
                    p.nombre,
                    style: TextStyle(
                      color: Colors.blue,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  subtitle: RichText(
                    text: TextSpan(
                      style: DefaultTextStyle.of(context).style,
                      children: [
                        TextSpan(
                          text: 'S/. ${p.precio.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.red,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: ' x ',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: '${p.cantidad}',
                          style: TextStyle(
                            color: Colors.yellow[700],
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: ' = ',
                          style: TextStyle(
                            color: Colors.black,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: 'S/. ${p.subtotal.toStringAsFixed(2)}',
                          style: TextStyle(
                            color: Colors.green,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        TextSpan(
                          text: '\nFecha: ',
                          style: TextStyle(color: Colors.black),
                        ),
                        TextSpan(
                          text: p.fecha,
                          style: TextStyle(fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: Icon(Icons.edit, color: Colors.yellow[700]),
                        onPressed: () => showProductoModal(p),
                      ),
                      IconButton(
                        icon: Icon(Icons.delete, color: Colors.red),
                        onPressed: () => deleteProducto(p.id!),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
          Padding(
            padding: EdgeInsets.all(16),
            child: Text(
              'TOTAL: S/. ${calcularTotal().toStringAsFixed(2)}',
              style: TextStyle(
                fontSize: 20,
                color: Colors.green,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }
}