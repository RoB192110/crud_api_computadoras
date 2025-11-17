// lib/features/computers/data/computer_repository_impl.dart
import '../domain/computer.dart';
import '../domain/computer_repository.dart';
import 'computer_remote_data_source.dart';

class ComputerRepositoryImpl implements ComputerRepository {
  final ComputerRemoteDataSource remoteDataSource;

  ComputerRepositoryImpl(this.remoteDataSource);

  @override
  Future<List<Computer>> getAll() => remoteDataSource.getAll();

  @override
  Future<Computer> create(Computer computer) =>
      remoteDataSource.create(computer);

  @override
  Future<void> update(Computer computer) => remoteDataSource.update(computer);

  @override
  Future<void> delete(String id) => remoteDataSource.delete(id);
}
