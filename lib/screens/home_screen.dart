import 'package:flutter/material.dart';
import '../models/producto.dart';
import '../models/pedido.dart';
import '../services/pocketbase_service.dart';
import 'dart:io' show Platform;
import 'package:flutter/foundation.dart' show kIsWeb;
import 'package:provider/provider.dart';
import '../services/carrito_provider.dart';

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  final PocketBaseService _service = PocketBaseService();
  late Future<List<Producto>> _productosFuture;
  late Future<List<Pedido>> _pedidosFuture;

  @override
  void initState() {
    super.initState();
    _refreshProductos();
  }

  void _refreshProductos() {
    setState(() {
      _productosFuture = _service.getProductos();
      _pedidosFuture = _service.getTodosLosPedidos();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Tienda de Ventas Productos'),
        actions: [
          IconButton(
            icon: const Icon(Icons.shopping_cart),
            onPressed: () => Navigator.pushNamed(context, '/carrito').then((_) => _refreshProductos()),
            tooltip: 'Carrito',
          ),
          IconButton(
            icon: const Icon(Icons.list_alt),
            onPressed: () => Navigator.pushNamed(context, '/pedidos'),
            tooltip: 'Pedidos',
          ),
          IconButton(
            icon: const Icon(Icons.history),
            onPressed: () => Navigator.pushNamed(context, '/historial'),
            tooltip: 'Historial',
          ),
          IconButton(
            icon: const Icon(Icons.admin_panel_settings),
            onPressed: () => Navigator.pushNamed(context, '/admin'),
            tooltip: 'Administrar productos',
          ),
        ],
      ),
      body: FutureBuilder<List<Producto>>(
        future: _productosFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          } else if (snapshot.hasError) {
            return Center(child: Text('Error de conexión: \n[32m${snapshot.error}[0m'));
          } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
            return const Center(child: Text('No hay productos disponibles.'));
          }
          final productos = snapshot.data!;
          return FutureBuilder<List<Pedido>>(
            future: _pedidosFuture,
            builder: (context, pedidosSnapshot) {
              if (pedidosSnapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              }
              final pedidos = pedidosSnapshot.data ?? [];
              // Calcular productos más pedidos
              final Map<String, int> conteoPedidos = {};
              for (final pedido in pedidos) {
                for (final prod in pedido.productos) {
                  final id = prod['id_producto'] as String?;
                  if (id != null && id.isNotEmpty) {
                    conteoPedidos[id] = (conteoPedidos[id] ?? 0) + (prod['cantidad'] as int? ?? 1);
                  }
                }
              }
              final productosMasPedidos = [...productos];
              productosMasPedidos.sort((a, b) => (conteoPedidos[b.id] ?? 0).compareTo(conteoPedidos[a.id] ?? 0));
              final topSellers = productosMasPedidos.take(5).toList();
              // Productos nuevos
              final productosNuevos = [...productos];
              productosNuevos.sort((a, b) => (b.created ?? DateTime(2000)).compareTo(a.created ?? DateTime(2000)));
              final topNew = productosNuevos.take(5).toList();
              // Destacados (puedes personalizar la lógica)
              final destacados = productos.take(5).toList();
              // Recientes vistos (puedes personalizar la lógica)
              final recentlyViewed = productos.skip(2).take(5).toList();
              // Comprados recientemente: productos de los últimos 5 pedidos
              final productosCompradosRecientemente = <Producto>[];
              final pedidosOrdenados = [...pedidos];
              pedidosOrdenados.sort((a, b) => b.fecha.compareTo(a.fecha));
              final idsRecientes = <String>{};
              for (final pedido in pedidosOrdenados.take(5)) {
                for (final prod in pedido.productos) {
                  final id = prod['id_producto'] as String?;
                  if (id != null && idsRecientes.add(id)) {
                    final p = productos.firstWhere(
                      (prodObj) => prodObj.id == id,
                      orElse: () => productos.first,
                    );
                    if (p != null) productosCompradosRecientemente.add(p);
                  }
                }
              }
              return SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    // Banner superior con PageView (sin dependencias externas)
                    _BannerDestacados(productos: destacados),
                    // Acciones rápidas (corregido overflow)
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 8.0, vertical: 8.0),
                      child: SizedBox(
                        height: 48,
                        child: SingleChildScrollView(
                          scrollDirection: Axis.horizontal,
                          child: Row(
                            children: const [
                              _QuickActionButton(icon: Icons.replay_30, label: 'Devoluciones'),
                              SizedBox(width: 8),
                              _QuickActionButton(icon: Icons.local_shipping, label: 'Envíos gratis'),
                              SizedBox(width: 8),
                              _QuickActionButton(icon: Icons.lock, label: 'Pagos seguros'),
                              SizedBox(width: 8),
                              _QuickActionButton(icon: Icons.new_releases, label: 'Nuevos'),
                            ],
                          ),
                        ),
                      ),
                    ),
                    // Todos los productos
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text('Todos los productos', style: Theme.of(context).textTheme.titleLarge),
                    ),
                    SizedBox(
                      height: 250,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: productos.length,
                        itemBuilder: (context, index) {
                          final producto = productos[index];
                          return _ProductCard(producto: producto);
                        },
                      ),
                    ),
                    // Más vendidos
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text('Más vendidos', style: Theme.of(context).textTheme.titleMedium),
                    ),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: topSellers.length,
                        itemBuilder: (context, index) {
                          final producto = topSellers[index];
                          return _MiniProductCard(producto: producto);
                        },
                      ),
                    ),
                    // Nuevos productos
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text('Nuevos', style: Theme.of(context).textTheme.titleMedium),
                    ),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: topNew.length,
                        itemBuilder: (context, index) {
                          final producto = topNew[index];
                          return _MiniProductCard(producto: producto);
                        },
                      ),
                    ),
                    // Comprados recientemente
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 8.0),
                      child: Text('Comprados recientemente', style: Theme.of(context).textTheme.titleMedium),
                    ),
                    SizedBox(
                      height: 140,
                      child: ListView.builder(
                        scrollDirection: Axis.horizontal,
                        itemCount: productosCompradosRecientemente.length,
                        itemBuilder: (context, index) {
                          final producto = productosCompradosRecientemente[index];
                          return _MiniProductCard(producto: producto);
                        },
                      ),
                    ),
                  ],
                ),
              );
            },
          );
        },
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: _refreshProductos,
        child: const Icon(Icons.refresh),
        tooltip: 'Recargar productos',
      ),
    );
  }
}

class _BannerDestacados extends StatelessWidget {
  final List<Producto> productos;

  const _BannerDestacados({required this.productos});

  @override
  Widget build(BuildContext context) {
    return Container(
      height: 180,
      margin: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: PageView.builder(
        itemCount: productos.length,
        itemBuilder: (context, index) {
          final producto = productos[index];
          return Card(
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
            elevation: 4,
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(16),
                image: producto.imagenUrl != null && producto.imagenUrl!.isNotEmpty
                    ? DecorationImage(
                        image: NetworkImage(producto.imagenUrl!),
                        fit: BoxFit.cover,
                      )
                    : null,
                color: Colors.grey[200],
              ),
              child: producto.imagenUrl == null || producto.imagenUrl!.isEmpty
                  ? Center(child: Icon(Icons.image, size: 80, color: Colors.grey[400]))
                  : null,
            ),
          );
        },
      ),
    );
  }
}

class _QuickActionButton extends StatelessWidget {
  final IconData icon;
  final String label;
  const _QuickActionButton({required this.icon, required this.label});

  @override
  Widget build(BuildContext context) {
    return ElevatedButton.icon(
      style: ElevatedButton.styleFrom(
        backgroundColor: Colors.blueAccent,
        foregroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      ),
      icon: Icon(icon, size: 20),
      label: Text(label, style: const TextStyle(fontSize: 12)),
      onPressed: () {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Funcionalidad próximamente disponible.')),
        );
      },
    );
  }
}

class _ProductCard extends StatelessWidget {
  final Producto producto;
  const _ProductCard({required this.producto});

  @override
  Widget build(BuildContext context) {
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 8),
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
      elevation: 4,
      child: Container(
        width: 140,
        padding: const EdgeInsets.only(bottom: 4),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (producto.stock == 0)
              Padding(
                padding: const EdgeInsets.only(top: 4.0, left: 6.0, right: 6.0),
                child: Text(
                  'SIN STOCK',
                  style: TextStyle(color: Colors.red, fontWeight: FontWeight.bold, fontSize: 13),
                ),
              ),
            ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: producto.imagenUrl != null && producto.imagenUrl!.isNotEmpty
                  ? Image.network(producto.imagenUrl!, height: 70, width: 140, fit: BoxFit.cover)
                  : Container(
                      height: 70,
                      width: 140,
                      color: Colors.grey[200],
                      child: Icon(Icons.image, size: 40, color: Colors.grey[400]),
                    ),
            ),
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text(producto.nombre, style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 14), maxLines: 1, overflow: TextOverflow.ellipsis),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Text(producto.descripcion, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
            ),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0),
              child: Text('Stock: ${producto.stock}', style: TextStyle(color: producto.stock == 0 ? Colors.red : Colors.black, fontSize: 12)),
            ),
            Padding(
              padding: const EdgeInsets.all(6.0),
              child: Text('Bs. ${producto.precio.toStringAsFixed(2)}', style: const TextStyle(color: Colors.green, fontSize: 13)),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 6.0, vertical: 2.0),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton.icon(
                  icon: const Icon(Icons.add_shopping_cart, size: 16),
                  label: const Text('Agregar', style: TextStyle(fontSize: 12)),
                  onPressed: producto.stock == 0 ? null : () {
                    final carrito = Provider.of<CarritoProvider>(context, listen: false);
                    carrito.agregarProducto(producto);
                    ScaffoldMessenger.of(context).showSnackBar(
                      SnackBar(content: Text('Producto agregado al carrito')),
                    );
                  },
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.orange,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                    minimumSize: const Size.fromHeight(28),
                    padding: const EdgeInsets.symmetric(horizontal: 0, vertical: 0),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MiniProductCard extends StatelessWidget {
  final Producto producto;
  const _MiniProductCard({required this.producto});

  @override
  Widget build(BuildContext context) {
    return Container(
      width: 100,
      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 8),
      child: Column(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: producto.imagenUrl != null && producto.imagenUrl!.isNotEmpty
                ? Image.network(producto.imagenUrl!, height: 60, width: 100, fit: BoxFit.cover)
                : Container(
                    height: 60,
                    width: 100,
                    color: Colors.grey[200],
                    child: Icon(Icons.image, size: 32, color: Colors.grey[400]),
                  ),
          ),
          Padding(
            padding: const EdgeInsets.only(top: 4.0),
            child: Text(producto.nombre, maxLines: 1, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 12)),
          ),
        ],
      ),
    );
  }
}
