import 'computer.dart';
import 'category.dart';

abstract class ComputerRepository {
  Future<List<Computer>> getComputers();
  Future<Computer> addComputer(Computer computer);
  Future<void> updateComputer(Computer computer);
  Future<void> deleteComputer(String id);
  Future<List<Category>> getCategories();
}
