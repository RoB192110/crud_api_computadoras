// lib/features/computers/presentation/state/computer_notifier.dart
import 'package:flutter/foundation.dart';

import '../../domain/computer.dart';
import '../../domain/computer_repository.dart';

class ComputerNotifier extends ChangeNotifier {
  final ComputerRepository repository;

  ComputerNotifier({required this.repository});

  List<Computer> _computers = [];
  bool _isLoading = false;
  String? _errorMessage;

  List<Computer> get computers => _computers;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;

  Future<void> loadComputers() async {
    _setLoading(true);
    try {
      _computers = await repository.getAll();
      _errorMessage = null;
    } catch (e) {
      _errorMessage = 'Error cargando datos: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> addComputer(Computer computer) async {
    _setLoading(true);
    try {
      final created = await repository.create(computer);
      _computers.add(created);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error creando computadora: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> updateComputer(Computer computer) async {
    _setLoading(true);
    try {
      await repository.update(computer);
      final index = _computers.indexWhere((c) => c.id == computer.id);
      if (index != -1) {
        _computers[index] = computer;
      }
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error actualizando computadora: $e';
    } finally {
      _setLoading(false);
    }
  }

  Future<void> deleteComputer(String id) async {
    _setLoading(true);
    try {
      await repository.delete(id);
      _computers.removeWhere((c) => c.id == id);
      _errorMessage = null;
      notifyListeners();
    } catch (e) {
      _errorMessage = 'Error eliminando computadora: $e';
    } finally {
      _setLoading(false);
    }
  }

  void _setLoading(bool value) {
    _isLoading = value;
    notifyListeners();
  }
}
