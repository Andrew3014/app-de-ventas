import 'dart:math';
import 'package:pocketbase/pocketbase.dart';
import '../models/producto.dart';
import '../models/pedido.dart';

String generarIdAleatorio(int longitud) {
  const chars = 'abcdefghijklmnopqrstuvwxyz0123456789';
  final rand = Random.secure();
  return List.generate(longitud, (index) => chars[rand.nextInt(chars.length)]).join();
}

Future<void> poblarDB() async {
  final pb = PocketBase('http://192.168.24.227:8090');

  // Limpiar colecciones antes de poblar
  final productosExist = await pb.collection('productos').getFullList();
  for (final prod in productosExist) {
    await pb.collection('productos').delete(prod.id);
  }
  final pedidosExist = await pb.collection('pedidos').getFullList();
  for (final ped in pedidosExist) {
    await pb.collection('pedidos').delete(ped.id);
  }

  // Productos de supermercado
  final productosSuper = [
    {
      'nombre': 'Arroz',
      'descripcion': 'Arroz blanco 1kg',
      'precio': 8.5,
      'stock': 50
    },
    {
      'nombre': 'Leche',
      'descripcion': 'Leche entera 1L',
      'precio': 7.0,
      'stock': 40
    },
    {
      'nombre': 'Pan',
      'descripcion': 'Pan de molde 500g',
      'precio': 6.0,
      'stock': 30
    },
    {
      'nombre': 'Azúcar',
      'descripcion': 'Azúcar refinada 1kg',
      'precio': 5.5,
      'stock': 35
    },
    {
      'nombre': 'Aceite',
      'descripcion': 'Aceite vegetal 900ml',
      'precio': 12.0,
      'stock': 25
    },
    {
      'nombre': 'Huevos',
      'descripcion': 'Maple de 30 huevos',
      'precio': 18.0,
      'stock': 20
    },
    {
      'nombre': 'Fideos',
      'descripcion': 'Fideos espagueti 500g',
      'precio': 4.5,
      'stock': 45
    },
    {
      'nombre': 'Sal',
      'descripcion': 'Sal fina 1kg',
      'precio': 2.5,
      'stock': 60
    },
    {
      'nombre': 'Queso',
      'descripcion': 'Queso fresco 250g',
      'precio': 15.0,
      'stock': 15
    },
    {
      'nombre': 'Jamon',
      'descripcion': 'Jamon cocido 200g',
      'precio': 14.0,
      'stock': 18
    },
    {
      'nombre': 'Mantequilla',
      'descripcion': 'Mantequilla 200g',
      'precio': 10.0,
      'stock': 22
    },
    {
      'nombre': 'Yogurt',
      'descripcion': 'Yogurt natural 1L',
      'precio': 9.0,
      'stock': 28
    },
    {
      'nombre': 'Galletas',
      'descripcion': 'Galletas surtidas 400g',
      'precio': 11.0,
      'stock': 32
    },
    {
      'nombre': 'Cereal',
      'descripcion': 'Cereal de maíz 300g',
      'precio': 13.0,
      'stock': 19
    },
    {
      'nombre': 'Jugo',
      'descripcion': 'Jugo de naranja 1L',
      'precio': 8.0,
      'stock': 27
    },
    {
      'nombre': 'Atún',
      'descripcion': 'Lata de at��n 170g',
      'precio': 7.5,
      'stock': 24
    },
    {
      'nombre': 'Sardinas',
      'descripcion': 'Lata de sardinas 125g',
      'precio': 6.5,
      'stock': 21
    },
    {
      'nombre': 'Pollo',
      'descripcion': 'Pollo entero 2kg',
      'precio': 38.0,
      'stock': 10
    },
    {
      'nombre': 'Carne',
      'descripcion': 'Carne de res 1kg',
      'precio': 42.0,
      'stock': 12
    },
    {
      'nombre': 'Manzana',
      'descripcion': 'Manzana roja 1kg',
      'precio': 16.0,
      'stock': 17
    },
  ];

  List<String> idsProductos = [];
  for (final prod in productosSuper) {
    String id;
    do {
      id = generarIdAleatorio(15);
    } while (idsProductos.contains(id));
    idsProductos.add(id);
    final producto = Producto(
      id: id,
      nombre: prod['nombre'] as String,
      descripcion: prod['descripcion'] as String,
      precio: prod['precio'] as double,
      stock: prod['stock'] as int,
      imagenUrl: '',
    );
    await pb.collection('productos').create(body: producto.toJson());
  }

  print('Productos de supermercado cargados correctamente.');
}

void main() async {
  await poblarDB();
  print('Base de datos poblada con productos y pedidos de ejemplo.');
}
