// lib/features/computers/data/computer_model.dart
import '../domain/computer.dart';

class ComputerModel extends Computer {
  const ComputerModel({
    String? id,
    required String nombre,
    required String marca,
    required double precio,
  }) : super(id: id, nombre: nombre, marca: marca, precio: precio);

  factory ComputerModel.fromFirebase(String id, Map<String, dynamic> json) {
    return ComputerModel(
      id: id,
      nombre: json['nombre'] ?? '',
      marca: json['marca'] ?? '',
      precio: (json['precio'] as num).toDouble(),
    );
  }

  Map<String, dynamic> toJson() {
    return {'nombre': nombre, 'marca': marca, 'precio': precio};
  }
}
