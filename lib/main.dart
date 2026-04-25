import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'db/producto.database.dart';
import 'models/producto.dart';

void main() {
  runApp(
    MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: const Color(0xFF3D5AFE)),
        useMaterial3: true,
      ),
      home: ProductoPage(),
    ),
  );
}

class ProductoPage extends StatefulWidget {
  @override
  State<ProductoPage> createState() => _ProductoPageState();
}

class _ProductoPageState extends State<ProductoPage> {
  List<Producto> productos = [];

  final _moneda = NumberFormat.currency(locale: 'en_US', symbol: 'S/. ');

  @override
  void initState() {
    super.initState();
    refresh();
  }

  Future refresh() async {
    productos = await ProductoDatabase.instance.readAll();
    setState(() {});
  }

  double calcularTotal() => productos.fold(0, (sum, p) => sum + p.subtotal);

  void _mostrarMensaje(String texto, {bool esError = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(
              esError ? Icons.error_outline : Icons.check_circle_outline,
              color: Colors.white,
              size: 20,
            ),
            const SizedBox(width: 8),
            Expanded(child: Text(texto)),
          ],
        ),
        backgroundColor:
            esError ? const Color(0xFFD32F2F) : const Color(0xFF388E3C),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        margin: const EdgeInsets.all(12),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future showProductoModal(Producto? producto) async {
    final nombreController =
        TextEditingController(text: producto?.nombre ?? '');
    final precioController = TextEditingController(
        text: producto != null ? producto.precio.toStringAsFixed(2) : '');
    final cantidadController = TextEditingController(
        text: producto != null ? producto.cantidad.toString() : '');
    final esNuevo = producto == null;

    // ✅ Variable de error manejada dentro del diálogo
    String? errorMensaje;

    await showDialog(
      context: context,
      builder: (_) => StatefulBuilder(
        builder: (context, setStateDialog) => Dialog(
          shape:
              RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
          // ✅ SingleChildScrollView: evita overflow cuando sube el teclado
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Encabezado
                Row(
                  children: [
                    Container(
                      padding: const EdgeInsets.all(8),
                      decoration: BoxDecoration(
                        color: const Color(0xFF3D5AFE).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(10),
                      ),
                      child: Icon(
                        esNuevo
                            ? Icons.add_box_outlined
                            : Icons.edit_outlined,
                        color: const Color(0xFF3D5AFE),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Text(
                      esNuevo ? 'Nuevo Producto' : 'Editar Producto',
                      style: const TextStyle(
                          fontSize: 18, fontWeight: FontWeight.bold),
                    ),
                  ],
                ),
                const SizedBox(height: 20),

                _buildField(
                  controller: nombreController,
                  label: 'Nombre del producto',
                  icon: Icons.label_outline,
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: precioController,
                  label: 'Precio (S/.)',
                  icon: Icons.attach_money,
                  keyboardType:
                      const TextInputType.numberWithOptions(decimal: true),
                ),
                const SizedBox(height: 14),
                _buildField(
                  controller: cantidadController,
                  label: 'Cantidad',
                  icon: Icons.inventory_2_outlined,
                  keyboardType: TextInputType.number,
                ),

                // ✅ Banner de error VISIBLE dentro del diálogo
                if (errorMensaje != null) ...[
                  const SizedBox(height: 12),
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.symmetric(
                        horizontal: 12, vertical: 10),
                    decoration: BoxDecoration(
                      color: const Color(0xFFFFEBEE),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: const Color(0xFFE53935)),
                    ),
                    child: Row(
                      children: [
                        const Icon(Icons.error_outline,
                            color: Color(0xFFE53935), size: 18),
                        const SizedBox(width: 8),
                        Expanded(
                          child: Text(
                            errorMensaje!,
                            style: const TextStyle(
                                color: Color(0xFFE53935), fontSize: 13),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],

                const SizedBox(height: 24),

                // Botones
                Row(
                  children: [
                    Expanded(
                      child: OutlinedButton(
                        onPressed: () => Navigator.pop(context),
                        style: OutlinedButton.styleFrom(
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Cancelar'),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: ElevatedButton(
                        onPressed: () async {
                          final nombre = nombreController.text.trim();
                          final precioTexto = precioController.text.trim();
                          final cantidadTexto = cantidadController.text.trim();
                          final precio = double.tryParse(precioTexto) ?? -1;
                          final cantidad = int.tryParse(cantidadTexto) ?? -1;

                          // ✅ PUNTO 2: Validar campos vacíos
                          if (nombre.isEmpty) {
                            setStateDialog(() => errorMensaje =
                                'El nombre no puede estar vacío.');
                            return;
                          }
                          if (precioTexto.isEmpty) {
                            setStateDialog(
                                () => errorMensaje = 'Ingrese un precio.');
                            return;
                          }
                          if (cantidadTexto.isEmpty) {
                            setStateDialog(
                                () => errorMensaje = 'Ingrese una cantidad.');
                            return;
                          }

                          // ✅ PUNTO 3: Validar negativos o cero
                          if (precio <= 0) {
                            setStateDialog(() =>
                                errorMensaje = 'El precio debe ser mayor a 0.');
                            return;
                          }
                          if (cantidad <= 0) {
                            setStateDialog(() => errorMensaje =
                                'La cantidad debe ser mayor a 0.');
                            return;
                          }

                          // Todo OK, limpiar error
                          setStateDialog(() => errorMensaje = null);

                          final fecha = DateFormat('yyyy-MM-dd HH:mm')
                              .format(DateTime.now());

                          // ✅ PUNTO 4: Confirmación exitosa o fallida
                          try {
                            if (esNuevo) {
                              await ProductoDatabase.instance.create(Producto(
                                nombre: nombre,
                                precio: precio,
                                cantidad: cantidad,
                                fecha: fecha,
                              ));
                            } else {
                              await ProductoDatabase.instance.update(Producto(
                                id: producto!.id,
                                nombre: nombre,
                                precio: precio,
                                cantidad: cantidad,
                                fecha: producto.fecha,
                              ));
                            }
                            Navigator.pop(context);
                            refresh();
                            _mostrarMensaje(esNuevo
                                ? '✓ Producto agregado correctamente.'
                                : '✓ Producto actualizado correctamente.');
                          } catch (e) {
                            setStateDialog(() => errorMensaje =
                                'Error al guardar. Intenta de nuevo.');
                          }
                        },
                        style: ElevatedButton.styleFrom(
                          backgroundColor: const Color(0xFF3D5AFE),
                          foregroundColor: Colors.white,
                          padding: const EdgeInsets.symmetric(vertical: 14),
                          shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(12)),
                        ),
                        child: const Text('Guardar',
                            style: TextStyle(fontWeight: FontWeight.bold)),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    TextInputType keyboardType = TextInputType.text,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(icon, size: 20, color: const Color(0xFF3D5AFE)),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF3D5AFE), width: 2),
        ),
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
      ),
    );
  }

  // ✅ PUNTO 6: Confirmación antes de eliminar
  Future deleteProducto(int id, String nombre) async {
    final confirmado = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: const Row(
          children: [
            Icon(Icons.warning_amber_rounded, color: Colors.orange),
            SizedBox(width: 8),
            Text('Confirmar'),
          ],
        ),
        content: Text('¿Estás seguro de eliminar el producto "$nombre"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('No', style: TextStyle(color: Colors.grey)),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(8)),
            ),
            onPressed: () => Navigator.pop(context, true),
            child: const Text('Sí, eliminar',
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );

    if (confirmado == true) {
      await ProductoDatabase.instance.delete(id);
      refresh();
      _mostrarMensaje('✓ "$nombre" eliminado correctamente.');
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF5F6FA),
      appBar: AppBar(
        backgroundColor: const Color(0xFF3D5AFE),
        foregroundColor: Colors.white,
        centerTitle: true,
        elevation: 0,
        title: const Text(
          'Mis Productos',
          style: TextStyle(fontWeight: FontWeight.bold, fontSize: 20),
        ),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Center(
              child: Container(
                padding:
                    const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: Colors.white.withOpacity(0.2),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${productos.length} items',
                  style: const TextStyle(fontSize: 13, color: Colors.white),
                ),
              ),
            ),
          ),
        ],
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => showProductoModal(null),
        backgroundColor: const Color(0xFF3D5AFE),
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
      body: Column(
        children: [
          // Banner total
          Container(
            width: double.infinity,
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
            decoration: const BoxDecoration(
              color: Color(0xFF3D5AFE),
              borderRadius: BorderRadius.only(
                bottomLeft: Radius.circular(28),
                bottomRight: Radius.circular(28),
              ),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Total acumulado',
                  style: TextStyle(color: Colors.white70, fontSize: 13),
                ),
                const SizedBox(height: 4),
                Text(
                  _moneda.format(calcularTotal()),
                  style: const TextStyle(
                    color: Colors.white,
                    fontSize: 32,
                    fontWeight: FontWeight.bold,
                    letterSpacing: 0.5,
                  ),
                ),
              ],
            ),
          ),

          const SizedBox(height: 12),

          // Lista de productos
          Expanded(
            child: productos.isEmpty
                ? Center(
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Icon(Icons.inventory_2_outlined,
                            size: 64, color: Colors.grey[300]),
                        const SizedBox(height: 12),
                        Text(
                          'Sin productos aún',
                          style: TextStyle(
                              color: Colors.grey[400], fontSize: 16),
                        ),
                        const SizedBox(height: 4),
                        Text(
                          'Toca "Agregar" para comenzar',
                          style: TextStyle(
                              color: Colors.grey[350], fontSize: 13),
                        ),
                      ],
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.fromLTRB(16, 4, 16, 100),
                    itemCount: productos.length,
                    itemBuilder: (context, index) {
                      final p = productos[index];
                      return Container(
                        margin: const EdgeInsets.only(bottom: 12),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(16),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.05),
                              blurRadius: 8,
                              offset: const Offset(0, 2),
                            ),
                          ],
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Row(
                            children: [
                              // Avatar con inicial
                              Container(
                                width: 48,
                                height: 48,
                                decoration: BoxDecoration(
                                  color: const Color(0xFF3D5AFE)
                                      .withOpacity(0.1),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                alignment: Alignment.center,
                                child: Text(
                                  p.nombre.isNotEmpty
                                      ? p.nombre[0].toUpperCase()
                                      : '?',
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: Color(0xFF3D5AFE),
                                  ),
                                ),
                              ),
                              const SizedBox(width: 14),

                              // Info del producto
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      p.nombre,
                                      style: const TextStyle(
                                        fontSize: 16,
                                        fontWeight: FontWeight.bold,
                                        color: Color(0xFF1A1A2E),
                                      ),
                                    ),
                                    const SizedBox(height: 4),

                                    // ✅ Wrap: evita overflow en precios largos
                                    Wrap(
                                      crossAxisAlignment:
                                          WrapCrossAlignment.center,
                                      children: [
                                        Text(
                                          _moneda.format(p.precio),
                                          style: const TextStyle(
                                            color: Color(0xFFE53935),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const Text(' × ',
                                            style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13)),
                                        Text(
                                          '${p.cantidad}',
                                          style: const TextStyle(
                                            color: Color(0xFFF57C00),
                                            fontWeight: FontWeight.w600,
                                            fontSize: 13,
                                          ),
                                        ),
                                        const Text(' = ',
                                            style: TextStyle(
                                                color: Colors.grey,
                                                fontSize: 13)),
                                        Text(
                                          _moneda.format(p.subtotal),
                                          style: const TextStyle(
                                            color: Color(0xFF2E7D32),
                                            fontWeight: FontWeight.bold,
                                            fontSize: 13,
                                          ),
                                        ),
                                      ],
                                    ),

                                    const SizedBox(height: 4),
                                    Row(
                                      children: [
                                        const Icon(Icons.access_time,
                                            size: 11, color: Colors.grey),
                                        const SizedBox(width: 3),
                                        Text(
                                          p.fecha,
                                          style: const TextStyle(
                                              fontSize: 11, color: Colors.grey),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                              ),

                              // Botones editar / eliminar
                              Column(
                                children: [
                                  InkWell(
                                    onTap: () => showProductoModal(p),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFF8E1),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.edit,
                                          size: 18, color: Color(0xFFF57C00)),
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  InkWell(
                                    onTap: () =>
                                        deleteProducto(p.id!, p.nombre),
                                    borderRadius: BorderRadius.circular(8),
                                    child: Container(
                                      padding: const EdgeInsets.all(6),
                                      decoration: BoxDecoration(
                                        color: const Color(0xFFFFEBEE),
                                        borderRadius:
                                            BorderRadius.circular(8),
                                      ),
                                      child: const Icon(Icons.delete,
                                          size: 18, color: Color(0xFFE53935)),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
        ],
      ),
    );
  }
}