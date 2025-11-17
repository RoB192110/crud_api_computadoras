// lib/features/computers/domain/computer.dart
class Computer {
  final String? id; // ID generado por Firebase
  final String nombre;
  final String marca;
  final double precio;

  const Computer({
    this.id,
    required this.nombre,
    required this.marca,
    required this.precio,
  });

  Computer copyWith({
    String? id,
    String? nombre,
    String? marca,
    double? precio,
  }) {
    return Computer(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      marca: marca ?? this.marca,
      precio: precio ?? this.precio,
    );
  }
}
