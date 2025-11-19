import '../domain/computer.dart';
import '../domain/category.dart';
import '../domain/computer_repository.dart';
import 'computer_remote_data_source.dart';

class ComputerRepositoryImpl implements ComputerRepository {
  final ComputerRemoteDataSource remoteDataSource;

  ComputerRepositoryImpl({required this.remoteDataSource});

  @override
  Future<List<Computer>> getComputers() {
    return remoteDataSource.getAllComputers();
  }

  @override
  Future<Computer> addComputer(Computer computer) {
    return remoteDataSource.createComputer(computer);
  }

  @override
  Future<void> updateComputer(Computer computer) {
    return remoteDataSource.updateComputer(computer);
  }

  @override
  Future<void> deleteComputer(String id) {
    return remoteDataSource.deleteComputer(id);
  }

  @override
  Future<List<Category>> getCategories() {
    return remoteDataSource.getCategories();
  }
}
