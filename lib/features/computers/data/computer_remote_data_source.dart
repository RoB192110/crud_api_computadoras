// lib/features/computers/data/computer_remote_data_source.dart
import 'dart:convert';
import 'package:http/http.dart' as http;

import '../domain/computer.dart';
import 'computer_model.dart';

class ComputerRemoteDataSource {
  // 👇 Tu URL de Firebase
  static const String _baseUrl =
      'https://crud-api-computadoras-default-rtdb.firebaseio.com';

  static const String _resource = 'computadoras';

  Uri _collectionUri() => Uri.parse('$_baseUrl/$_resource.json');

  Uri _itemUri(String id) => Uri.parse('$_baseUrl/$_resource/$id.json');

  Future<List<Computer>> getAll() async {
    final response = await http.get(_collectionUri());

    if (response.statusCode == 200) {
      if (response.body == 'null') {
        return [];
      }
      final Map<String, dynamic> data = jsonDecode(response.body);
      return data.entries
          .map((e) => ComputerModel.fromFirebase(e.key, e.value))
          .toList();
    } else {
      throw Exception(
        'Error al obtener computadoras: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<Computer> create(Computer computer) async {
    final model = ComputerModel(
      nombre: computer.nombre,
      marca: computer.marca,
      precio: computer.precio,
    );

    final response = await http.post(
      _collectionUri(),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode == 200) {
      final Map<String, dynamic> data = jsonDecode(response.body);
      final String newId = data['name'];

      return computer.copyWith(id: newId);
    } else {
      throw Exception(
        'Error al crear computadora: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<void> update(Computer computer) async {
    if (computer.id == null) {
      throw Exception('La computadora no tiene id');
    }

    final model = ComputerModel(
      id: computer.id,
      nombre: computer.nombre,
      marca: computer.marca,
      precio: computer.precio,
    );

    final response = await http.patch(
      _itemUri(computer.id!),
      headers: {'Content-Type': 'application/json'},
      body: jsonEncode(model.toJson()),
    );

    if (response.statusCode != 200) {
      throw Exception(
        'Error al actualizar computadora: ${response.statusCode} - ${response.body}',
      );
    }
  }

  Future<void> delete(String id) async {
    final response = await http.delete(_itemUri(id));

    if (response.statusCode != 200 && response.statusCode != 204) {
      throw Exception(
        'Error al eliminar computadora: ${response.statusCode} - ${response.body}',
      );
    }
  }
}
