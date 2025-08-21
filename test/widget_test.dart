import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:flu_ventas/app.dart';

void main() {
  testWidgets('AppVentas renders without errors', (WidgetTester tester) async {
    await tester.pumpWidget(const AppVentas());
    // Verifica que la pantalla principal se muestra correctamente
    expect(find.byType(AppVentas), findsOneWidget);
    expect(find.text('Catálogo de Productos'), findsOneWidget);
  });
}