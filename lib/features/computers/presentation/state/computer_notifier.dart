import 'package:flutter/foundation.dart';

import '../../domain/computer.dart' as domain;
import '../../domain/category.dart' as model;
import '../../domain/computer_repository.dart';

class ComputerNotifier extends ChangeNotifier {
  final ComputerRepository repository;

  ComputerNotifier({required this.repository});

  // ====== estado interno ======
  List<domain.Computer> _computers = [];
  List<model.Category> _categories = [];
  String? _selectedCategoryId;

  bool _isLoading = false;
  String? _errorMessage;

  // ====== getters públicos ======
  List<domain.Computer> get computers {
    // Si no hay filtro, devolvemos todo
    if (_selectedCategoryId == null) return _computers;

    // Si hay filtro, solo las de esa categoría
    return _computers
        .where((c) => c.categoriaId == _selectedCategoryId)
        .toList();
  }

  List<model.Category> get categories => _categories;

  String? get selectedCategoryId => _selectedCategoryId;

  bool get isLoading => _isLoading;

  String? get errorMessage => _errorMessage;

  // Cambiar categoría seleccionada para el filtro
  void setSelectedCategoryId(String? id) {
    _selectedCategoryId = id;
    notifyListeners();
  }

  // ====== carga de datos ======
  Future<void> loadComputers() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      _computers = await repository.getComputers();
    } catch (e) {
      _errorMessage = 'Error al cargar computadoras: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> loadCategories() async {
    try {
      _categories = await repository.getCategories();
      notifyListeners();
    } catch (e) {
      // No rompemos la app si falla, solo guardamos el error
      _errorMessage ??= 'Error al cargar categorías: $e';
      notifyListeners();
    }
  }

  // ====== CRUD COMPUTERS ======
  Future<void> addComputer(domain.Computer computer) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.addComputer(computer);
      // Volvemos a cargar la lista para reflejar cambios
      await loadComputers();
    } catch (e) {
      _errorMessage = 'Error al crear computadora: $e';
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> updateComputer(domain.Computer computer) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.updateComputer(computer);

      final index = _computers.indexWhere((c) => c.id == computer.id);
      if (index != -1) {
        _computers[index] = computer;
      }
    } catch (e) {
      _errorMessage = 'Error al actualizar computadora: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> deleteComputer(String id) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      await repository.deleteComputer(id);
      _computers.removeWhere((c) => c.id == id);
    } catch (e) {
      _errorMessage = 'Error al eliminar computadora: $e';
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ====== filtro por categoría ======
  void setSelectedCategory(String? categoryId) {
    _selectedCategoryId = categoryId;
    notifyListeners();
  }
}
