import 'producto.dart';

class Pedido {
  final String id;
  final List<Map<String, dynamic>> productos;
  final String estado;
  final DateTime fecha;
  final String? usuario;

  Pedido({
    required this.id,
    required this.productos,
    required this.estado,
    required this.fecha,
    this.usuario,
  });

  factory Pedido.fromJson(Map<String, dynamic> json) {
    return Pedido(
      id: json['id']?.toString() ?? '',
      productos: (json['productos'] is List)
          ? List<Map<String, dynamic>>.from(json['productos'].map((e) => Map<String, dynamic>.from(e)))
          : <Map<String, dynamic>>[],
      estado: json['estado']?.toString() ?? 'pendiente',
      fecha: (json['fecha'] != null && json['fecha'] is String)
          ? DateTime.tryParse(json['fecha']) ?? DateTime.now()
          : DateTime.now(),
      usuario: json['usuario']?.toString(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'productos': productos,
        'estado': estado,
        'fecha': fecha.toIso8601String(),
        if (usuario != null) 'usuario': usuario,
      };
}
