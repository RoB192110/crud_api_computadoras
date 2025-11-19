class Computer {
  final String? id;
  final String nombre;
  final String marca;
  final double precio;
  final String? categoriaId;

  const Computer({
    this.id,
    required this.nombre,
    required this.marca,
    required this.precio,
    this.categoriaId,
  });

  Computer copyWith({
    String? id,
    String? nombre,
    String? marca,
    double? precio,
    String? categoriaId,
  }) {
    return Computer(
      id: id ?? this.id,
      nombre: nombre ?? this.nombre,
      marca: marca ?? this.marca,
      precio: precio ?? this.precio,
      categoriaId: categoriaId ?? this.categoriaId,
    );
  }
}
