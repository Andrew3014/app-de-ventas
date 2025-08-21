import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../services/pocketbase_service.dart';
import 'pedidos_screen.dart';

class ProductosAdminScreen extends StatefulWidget {
  const ProductosAdminScreen({super.key});

  @override
  State<ProductosAdminScreen> createState() => _ProductosAdminScreenState();
}

class _ProductosAdminScreenState extends State<ProductosAdminScreen> {
  final PocketBaseService _service = PocketBaseService();
  late Future<List<Producto>> _productosFuture;

  @override
  void initState() {
    super.initState();
    _productosFuture = _service.getProductos();
  }

  void _refrescar() {
    setState(() {
      _productosFuture = _service.getProductos();
    });
  }

  void _mostrarFormulario({Producto? producto}) async {
    final resultado = await showDialog<Producto>(
      context: context,
      builder: (context) => _ProductoForm(producto: producto),
    );
    if (resultado != null) {
      if (producto == null) {
        await _service.crearProducto(resultado);
      } else {
        await _service.actualizarProducto(producto.id, resultado);
      }
      _refrescar();
    }
  }

  void _eliminarProducto(String id) async {
    await _service.eliminarProducto(id);
    _refrescar();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Administrar Productos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.receipt_long),
            tooltip: 'Ver todos los pedidos',
            onPressed: () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const PedidosScreen(mostrarTodos: true),
                ),
              );
            },
          ),
        ],
      ),
      body: FutureBuilder<List<Producto>>(
        future: _productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos.'));
          }
          final productos = snapshot.data!;
          return ListView.builder(
            itemCount: productos.length,
            itemBuilder: (context, index) {
              final p = productos[index];
              return ListTile(
                leading: p.imagenUrl != null && p.imagenUrl!.isNotEmpty
                    ? Image.network(p.imagenUrl!, width: 40, height: 40, fit: BoxFit.cover)
                    : const Icon(Icons.image, size: 40),
                title: Text(p.nombre, style: const TextStyle(color: Colors.white)),
                subtitle: Text('Stock: ${p.stock}  |  Bs. ${p.precio.toStringAsFixed(2)}', style: const TextStyle(color: Colors.white)),
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit, color: Colors.white),
                      onPressed: () => _mostrarFormulario(producto: p),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete, color: Colors.white),
                      onPressed: () => _eliminarProducto(p.id),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () => _mostrarFormulario(),
        child: const Icon(Icons.add),
        tooltip: 'Agregar producto',
      ),
    );
  }
}

class _ProductoForm extends StatefulWidget {
  final Producto? producto;
  const _ProductoForm({this.producto});

  @override
  State<_ProductoForm> createState() => _ProductoFormState();
}

class _ProductoFormState extends State<_ProductoForm> {
  final _formKey = GlobalKey<FormState>();
  late TextEditingController _nombre;
  late TextEditingController _descripcion;
  late TextEditingController _precio;
  late TextEditingController _stock;
  late TextEditingController _imagenUrl;

  @override
  void initState() {
    super.initState();
    _nombre = TextEditingController(text: widget.producto?.nombre ?? '');
    _descripcion = TextEditingController(text: widget.producto?.descripcion ?? '');
    _precio = TextEditingController(text: widget.producto?.precio.toString() ?? '');
    _stock = TextEditingController(text: widget.producto?.stock.toString() ?? '');
    _imagenUrl = TextEditingController(text: widget.producto?.imagenUrl ?? '');
  }

  @override
  void dispose() {
    _nombre.dispose();
    _descripcion.dispose();
    _precio.dispose();
    _stock.dispose();
    _imagenUrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AlertDialog(
      title: Text(widget.producto == null ? 'Agregar Producto' : 'Editar Producto'),
      content: SingleChildScrollView(
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextFormField(
                controller: _nombre,
                decoration: const InputDecoration(labelText: 'Nombre'),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              TextFormField(
                controller: _descripcion,
                decoration: const InputDecoration(labelText: 'Descripción'),
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              TextFormField(
                controller: _precio,
                decoration: const InputDecoration(labelText: 'Precio (Bs.)'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              TextFormField(
                controller: _stock,
                decoration: const InputDecoration(labelText: 'Stock'),
                keyboardType: TextInputType.number,
                validator: (v) => v == null || v.isEmpty ? 'Obligatorio' : null,
              ),
              TextFormField(
                controller: _imagenUrl,
                decoration: const InputDecoration(labelText: 'URL de imagen'),
              ),
            ],
          ),
        ),
      ),
      actions: [
        TextButton(
          onPressed: () => Navigator.pop(context),
          child: const Text('Cancelar'),
        ),
        ElevatedButton(
          onPressed: () {
            if (_formKey.currentState!.validate()) {
              // Generar un id único si es un producto nuevo
              final String id = widget.producto?.id != null && widget.producto!.id.isNotEmpty
                  ? widget.producto!.id
                  : DateTime.now().millisecondsSinceEpoch.toString();
              final producto = Producto(
                id: id,
                nombre: _nombre.text,
                descripcion: _descripcion.text,
                precio: double.tryParse(_precio.text) ?? 0,
                stock: int.tryParse(_stock.text) ?? 0,
                imagenUrl: _imagenUrl.text.isNotEmpty ? _imagenUrl.text : null,
              );
              Navigator.pop(context, producto);
            }
          },
          child: const Text('Guardar'),
        ),
      ],
    );
  }
}
