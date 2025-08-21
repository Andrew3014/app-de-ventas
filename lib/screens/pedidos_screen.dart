import 'package:flutter/material.dart';
import '../models/pedido.dart';
import '../models/producto.dart';
import '../services/pocketbase_service.dart';

class PedidosScreen extends StatefulWidget {
  final bool mostrarTodos;
  const PedidosScreen({super.key, this.mostrarTodos = false});

  @override
  State<PedidosScreen> createState() => _PedidosScreenState();
}

class _PedidosScreenState extends State<PedidosScreen> {
  final PocketBaseService _service = PocketBaseService();
  late Future<List<Pedido>> _pedidosFuture;
  final String userId = 'demo_user'; // Cambia esto por el id real del usuario autenticado

  @override
  void initState() {
    super.initState();
    _refreshPedidos();
  }

  void _refreshPedidos() {
    setState(() {
      if (widget.mostrarTodos) {
        _pedidosFuture = _service.getTodosLosPedidos();
      } else {
        _pedidosFuture = _service.getPedidosUsuario(userId);
      }
    });
  }

  void _eliminarPedido(String id) async {
    await _service.eliminarPedido(id);
    _refreshPedidos();
  }

  void _cambiarEstadoPedido(Pedido pedido) async {
    final nuevoEstado = await showDialog<String>(
      context: context,
      builder: (context) => SimpleDialog(
        title: const Text('Cambiar estado del pedido'),
        children: [
          SimpleDialogOption(
            child: const Text('pendiente'),
            onPressed: () => Navigator.pop(context, 'pendiente'),
          ),
          SimpleDialogOption(
            child: const Text('entregado'),
            onPressed: () => Navigator.pop(context, 'entregado'),
          ),
          SimpleDialogOption(
            child: const Text('cancelado'),
            onPressed: () => Navigator.pop(context, 'cancelado'),
          ),
        ],
      ),
    );
    if (nuevoEstado != null && nuevoEstado != pedido.estado) {
      final actualizado = Pedido(
        id: pedido.id,
        productos: pedido.productos,
        estado: nuevoEstado,
        fecha: pedido.fecha,
      );
      await _service.actualizarPedido(pedido.id, actualizado);
      _refreshPedidos();
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Pedidos realizados')),
      body: FutureBuilder<List<Pedido>>(
        future: _pedidosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error: ${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay pedidos.'));
          }
          final pedidos = snapshot.data!;
          // Obtener productos para mostrar nombres
          return FutureBuilder<List<Producto>>(
            future: _service.getProductos(),
            builder: (context, productosSnapshot) {
              if (productosSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (productosSnapshot.hasError) {
                return Center(child: Text('Error al cargar productos: ${productosSnapshot.error}'));
              } else if (!productosSnapshot.hasData) {
                return const Center(child: Text('No se pudieron cargar los productos.'));
              }
              final productos = productosSnapshot.data!;
              final idToNombre = {for (var p in productos) p.id: p.nombre};
              return ListView.builder(
                itemCount: pedidos.length,
                itemBuilder: (context, index) {
                  final pedido = pedidos[index];
                  return Card(
                    margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                    child: ExpansionTile(
                      title: Text('Pedido #${pedido.id}'),
                      subtitle: Text('Estado: ${pedido.estado}\nFecha: ${pedido.fecha.toLocal()}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: const Icon(Icons.edit),
                            tooltip: 'Cambiar estado',
                            onPressed: () => _cambiarEstadoPedido(pedido),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete),
                            onPressed: () => _eliminarPedido(pedido.id),
                          ),
                        ],
                      ),
                      children: [
                        Padding(
                          padding: const EdgeInsets.only(left: 16, right: 16, bottom: 12),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              const Text('Productos:', style: TextStyle(fontWeight: FontWeight.bold)),
                              ...pedido.productos.map((p) {
                                final nombre = idToNombre[p['id_producto']] ?? p['id_producto'];
                                return Text('- $nombre x${p['cantidad']}');
                              }).toList(),
                            ],
                          ),
                        ),
                      ],
                    ),
                  );
                },
              );
            },
          );
        },
      ),
    );
  }
}
