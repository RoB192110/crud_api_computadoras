// lib/main.dart
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'features/computers/data/computer_remote_data_source.dart';
import 'features/computers/data/computer_repository_impl.dart';
import 'features/computers/presentation/state/computer_notifier.dart';
import 'features/computers/presentation/pages/computer_list_page.dart';

void main() {
  runApp(const CrudApiApp());
}

class CrudApiApp extends StatelessWidget {
  const CrudApiApp({super.key});

  @override
  Widget build(BuildContext context) {
    final remoteDataSource = ComputerRemoteDataSource();
    final repository = ComputerRepositoryImpl(remoteDataSource);

    return ChangeNotifierProvider(
      create: (_) => ComputerNotifier(repository: repository),
      child: MaterialApp(
        title: 'CRUD API Computadoras',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.blue),
          useMaterial3: true,
        ),
        home: const ComputerListPage(),
      ),
    );
  }
}
