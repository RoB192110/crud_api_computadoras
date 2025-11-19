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
    final repository = ComputerRepositoryImpl(
      remoteDataSource: remoteDataSource,
    );

    return ChangeNotifierProvider(
      create: (_) => ComputerNotifier(repository: repository),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'CRUD API Computadoras',
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(
            seedColor: Colors.blue,
            brightness: Brightness.light,
          ),
          appBarTheme: const AppBarTheme(centerTitle: true, elevation: 0),
          cardTheme: const CardThemeData(
            elevation: 3,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.all(Radius.circular(18)),
            ),
          ),
        ),
        home: const ComputerListPage(),
      ),
    );
  }
}
