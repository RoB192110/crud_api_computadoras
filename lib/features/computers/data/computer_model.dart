import '../domain/computer.dart';

class ComputerModel extends Computer {
  const ComputerModel({
    String? id,
    required String nombre,
    required String marca,
    required double precio,
    String? categoriaId,
  }) : super(
         id: id,
         nombre: nombre,
         marca: marca,
         precio: precio,
         categoriaId: categoriaId,
       );

  factory ComputerModel.fromFirebase(String id, Map<String, dynamic> json) {
    return ComputerModel(
      id: id,
      nombre: (json['nombre'] ?? '') as String,
      marca: (json['marca'] ?? '') as String,
      precio: (json['precio'] ?? 0).toDouble(),
      categoriaId: json['categoriaId'] as String?,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'nombre': nombre,
      'marca': marca,
      'precio': precio,
      if (categoriaId != null) 'categoriaId': categoriaId,
    };
  }
}
