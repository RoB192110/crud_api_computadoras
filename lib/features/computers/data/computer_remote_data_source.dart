import 'dart:convert';

import 'package:http/http.dart' as http;

import '../domain/computer.dart';
import '../domain/category.dart';
import 'computer_model.dart';

class ComputerRemoteDataSource {
  // 🔗 TU URL base de Firebase (sin .json al final)
  static const String _baseUrl =
      'https://crud-api-computadoras-default-rtdb.firebaseio.com';

  static const String _computersResource = 'computadoras';
  static const String _categoriesResource = 'categorias';

  Uri _collectionComputersUri() =>
      Uri.parse('$_baseUrl/$_computersResource.json');

  Uri _itemComputerUri(String id) =>
      Uri.parse('$_baseUrl/$_computersResource/$id.json');

  Uri _categoriesUri() => Uri.parse('$_baseUrl/$_categoriesResource.json');

  // ============ COMPUTERS ============

  Future<List<Computer>> getAllComputers() async {
    final response = await http.get(_collectionComputersUri());

    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener computadoras: ${response.statusCode} - ${response.body}',
      );
    }

    if (response.body == 'null') {
      return [];
    }

    final Map<String, dynamic> data = jsonDecode(response.body);

    return data.entries
        .map(
          (e) => ComputerModel.fromFirebase(
            e.key,
            Map<String, dynamic>.from(e.value),
          ),
        )
        .toList();
  }

  Future<Computer> createComputer(Computer computer) async {
    final model = ComputerModel(
      nombre: computer.nombre,
      marca: computer.marca,
      precio: computer.precio,
      categoriaId: computer.categoriaId,
    );

    final response = await http.post(
      _collectionComputersUri(),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Error al crear computadora: ${response.statusCode} - ${response.body}',
      );
    }

    // Firebase devuelve: { "name": "-Oe123abc..." }
    final Map<String, dynamic> body = jsonDecode(response.body);
    final String id = body['name'];

    return Computer(
      id: id,
      nombre: computer.nombre,
      marca: computer.marca,
      precio: computer.precio,
      categoriaId: computer.categoriaId,
    );
  }

  Future<void> updateComputer(Computer computer) async {
    if (computer.id == null) {
      throw Exception('La computadora no tiene id');
    }

    final model = ComputerModel(
      nombre: computer.nombre,
      marca: computer.marca,
      precio: computer.precio,
      categoriaId: computer.categoriaId,
    );

    final response = await http.patch(
      _itemComputerUri(computer.id!),
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Error al actualizar computadora: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<void> deleteComputer(String id) async {
    final response = await http.delete(_itemComputerUri(id));

    if (response.statusCode != 200) {
      throw Exception(
        'Error al eliminar computadora: ${response.statusCode} - ${response.body}',
      );
    }
  }

  // ============ CATEGORIES ============

  Future<List<Category>> getCategories() async {
    final response = await http.get(_categoriesUri());

    if (response.statusCode != 200) {
      throw Exception(
        'Error al obtener categorías: ${response.statusCode} - ${response.body}',
      );
    }

    if (response.body == 'null') return [];

    final Map<String, dynamic> data = jsonDecode(response.body);

    return data.entries
        .map(
          (e) =>
              Category(id: e.key, nombre: (e.value['nombre'] ?? '') as String),
        )
        .toList();
  }
}
