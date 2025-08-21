import 'package:flutter/material.dart';
import 'app.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // await poblarBaseDeDatos(); // <-- Solo para poblar la base de datos una vez
  runApp(const AppVentas());
}
