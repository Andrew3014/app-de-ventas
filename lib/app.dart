import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'services/carrito_provider.dart';
import 'screens/home_screen.dart';
import 'screens/productos_screen.dart';
import 'screens/carrito_screen.dart';
import 'screens/pedidos_screen.dart';
import 'screens/historial_screen.dart';
import 'screens/productos_admin_screen.dart';

class AppVentas extends StatelessWidget {
  const AppVentas({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (_) => CarritoProvider(),
      child: MaterialApp(
        title: 'App Ventas',
        theme: ThemeData(
          primarySwatch: Colors.deepPurple,
          scaffoldBackgroundColor: Color(0xFF6C2EB7), // Morado
          appBarTheme: AppBarTheme(
            backgroundColor: Color(0xFF4B1869), // Morado oscuro
            foregroundColor: Colors.white,
            iconTheme: IconThemeData(color: Colors.white),
            titleTextStyle: TextStyle(color: Colors.white, fontSize: 20, fontWeight: FontWeight.bold),
          ),
          textTheme: ThemeData.light().textTheme.apply(
            bodyColor: Colors.amberAccent, // Letras que resaltan en morado
            displayColor: Colors.amberAccent,
          ),
          elevatedButtonTheme: ElevatedButtonThemeData(
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.amberAccent,
              foregroundColor: Colors.deepPurple,
              textStyle: const TextStyle(fontWeight: FontWeight.bold),
            ),
          ),
          floatingActionButtonTheme: FloatingActionButtonThemeData(
            backgroundColor: Colors.amberAccent,
            foregroundColor: Colors.deepPurple,
          ),
          inputDecorationTheme: InputDecorationTheme(
            filled: true,
            fillColor: Colors.white.withOpacity(0.1),
            labelStyle: TextStyle(color: Colors.amberAccent),
            enabledBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.amberAccent),
              borderRadius: BorderRadius.circular(12),
            ),
            focusedBorder: OutlineInputBorder(
              borderSide: BorderSide(color: Colors.amberAccent, width: 2),
              borderRadius: BorderRadius.circular(12),
            ),
          ),
        ),
        initialRoute: '/',
        routes: {
          '/': (context) => const HomeScreen(),
          '/productos': (context) => const ProductosScreen(),
          '/carrito': (context) => const CarritoScreen(),
          '/pedidos': (context) => const PedidosScreen(),
          '/historial': (context) => const HistorialScreen(),
          '/admin': (context) => const ProductosAdminScreen(),
        },
      ),
    );
  }
}
