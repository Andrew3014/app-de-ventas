import 'package:flutter/material.dart';
import '../services/pocketbase_service.dart';
import '../models/pedido.dart';
import '../models/producto.dart';

class HistorialScreen extends StatelessWidget {
  const HistorialScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final PocketBaseService service = PocketBaseService();
    return Scaffold(
      appBar: AppBar(title: const Text('Historial de Pedidos')),
      body: FutureBuilder<List<Pedido>>(
        future: service.getPedidosUsuario('123456789101112'),
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error al cargar pedidos: \n${snapshot.error}'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay pedidos realizados.'));
          }
          final pedidos = snapshot.data!;
          // Obtener productos para mostrar nombres
          return FutureBuilder<List<Producto>>(
            future: service.getProductos(),
            builder: (context, productosSnapshot) {
              if (productosSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (productosSnapshot.hasError) {
                return Center(child: Text('Error al cargar productos: \n${productosSnapshot.error}'));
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
                    margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
                    child: ListTile(
                      title: Text('Pedido #${pedido.id}'),
                      subtitle: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('Fecha: ${pedido.fecha.toLocal().toString().split(".")[0]}'),
                          Text('Estado: ${pedido.estado}'),
                          const SizedBox(height: 4),
                          Text('Productos:'),
                          ...pedido.productos.map((p) {
                            final nombre = idToNombre[p['id_producto']] ?? p['id_producto'];
                            return Text('- $nombre x${p['cantidad']}');
                          }).toList(),
                        ],
                      ),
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
