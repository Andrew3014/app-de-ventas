import 'package:pocketbase/pocketbase.dart';
import '../models/producto.dart';
import '../models/pedido.dart';

class PocketBaseService {
  final PocketBase pb = PocketBase('http://10.0.2.2:8090');

  PocketBaseService() {
    print('PocketBase URL usada: http://10.0.2.2:8090');
  }

  // CRUD Productos
  Future<List<Producto>> getProductos() async {
    final result = await pb.collection('productos').getFullList();
    return result.map((item) {
      final data = Map<String, dynamic>.from(item.data);
      data['id'] = item.id; // Asegura que el id de PocketBase se use correctamente
      return Producto.fromJson(data);
    }).toList();
  }

  Future<Producto> crearProducto(Producto producto) async {
    final record = await pb.collection('productos').create(body: producto.toJson());
    return Producto.fromJson(record.data);
  }

  Future<Producto> actualizarProducto(String id, Producto producto) async {
    final record = await pb.collection('productos').update(id, body: producto.toJson());
    return Producto.fromJson(record.data);
  }

  Future<void> eliminarProducto(String id) async {
    await pb.collection('productos').delete(id);
  }

  // CRUD Pedidos
  Future<List<Pedido>> getPedidosUsuario(String userId) async {
    final result = await pb.collection('pedidos').getList(filter: 'usuario = "$userId"');
    return result.items.map((item) => Pedido.fromJson(item.data)).toList();
  }

  Future<Pedido> crearPedido(Pedido pedido) async {
    final record = await pb.collection('pedidos').create(body: pedido.toJson());
    return Pedido.fromJson(record.data);
  }

  Future<Pedido> actualizarPedido(String id, Pedido pedido) async {
    final record = await pb.collection('pedidos').update(id, body: pedido.toJson());
    return Pedido.fromJson(record.data);
  }

  Future<void> eliminarPedido(String id) async {
    await pb.collection('pedidos').delete(id);
  }

  Future<List<Pedido>> getTodosLosPedidos() async {
    final result = await pb.collection('pedidos').getFullList();
    return result.map((item) {
      final data = Map<String, dynamic>.from(item.data);
      data['id'] = item.id;
      return Pedido.fromJson(data);
    }).toList();
  }
}
