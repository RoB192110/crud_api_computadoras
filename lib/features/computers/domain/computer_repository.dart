// lib/features/computers/domain/computer_repository.dart
import 'computer.dart';

abstract class ComputerRepository {
  Future<List<Computer>> getAll();
  Future<Computer> create(Computer computer);
  Future<void> update(Computer computer);
  Future<void> delete(String id);
}
