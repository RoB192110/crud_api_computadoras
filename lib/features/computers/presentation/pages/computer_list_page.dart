import 'package:flutter/material.dart';
import 'package:provider/provider.dart'; // 👈 ESTE IMPORT

import '../../domain/computer.dart';
import '../state/computer_notifier.dart';

class ComputerListPage extends StatefulWidget {
  const ComputerListPage({super.key});

  @override
  State<ComputerListPage> createState() => _ComputerListPageState();
}

class _ComputerListPageState extends State<ComputerListPage> {
  final TextEditingController _nombreController = TextEditingController();
  final TextEditingController _marcaController = TextEditingController();
  final TextEditingController _precioController = TextEditingController();

  bool _initialized = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_initialized) {
      final notifier = context.read<ComputerNotifier>();
      notifier.loadComputers();
      _initialized = true;
    }
  }

  @override
  void dispose() {
    _nombreController.dispose();
    _marcaController.dispose();
    _precioController.dispose();
    super.dispose();
  }

  void _showMessage(String msg) {
    ScaffoldMessenger.of(context).showSnackBar(SnackBar(content: Text(msg)));
  }

  void _showComputerForm({Computer? computer}) {
    final bool isEditing = computer != null;

    if (isEditing) {
      _nombreController.text = computer!.nombre;
      _marcaController.text = computer.marca;
      _precioController.text = computer.precio.toString();
    } else {
      _nombreController.clear();
      _marcaController.clear();
      _precioController.clear();
    }

    showDialog(
      context: context,
      builder: (_) => AlertDialog(
        title: Text(isEditing ? 'Editar computadora' : 'Nueva computadora'),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre',
                  icon: Icon(Icons.computer),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _marcaController,
                decoration: const InputDecoration(
                  labelText: 'Marca',
                  icon: Icon(Icons.branding_watermark),
                ),
              ),
              const SizedBox(height: 8),
              TextField(
                controller: _precioController,
                keyboardType: TextInputType.number,
                decoration: const InputDecoration(
                  labelText: 'Precio',
                  icon: Icon(Icons.attach_money),
                ),
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () async {
              final nombre = _nombreController.text.trim();
              final marca = _marcaController.text.trim();
              final precioText = _precioController.text.trim();

              if (nombre.isEmpty || marca.isEmpty || precioText.isEmpty) {
                _showMessage('Todos los campos son obligatorios');
                return;
              }

              final double? precio = double.tryParse(precioText);
              if (precio == null) {
                _showMessage('Precio inválido');
                return;
              }

              final notifier = context.read<ComputerNotifier>();

              if (isEditing) {
                final updated = Computer(
                  id: computer!.id,
                  nombre: nombre,
                  marca: marca,
                  precio: precio,
                );
                await notifier.updateComputer(updated);
                if (notifier.errorMessage == null) {
                  _showMessage('Computadora actualizada');
                }
              } else {
                final newComputer = Computer(
                  nombre: nombre,
                  marca: marca,
                  precio: precio,
                );
                await notifier.addComputer(newComputer);
                if (notifier.errorMessage == null) {
                  _showMessage('Computadora creada');
                }
              }

              if (context.mounted) {
                Navigator.pop(context);
              }
            },
            child: Text(isEditing ? 'GUARDAR CAMBIOS' : 'CREAR'),
          ),
        ],
      ),
    );
  }

  Future<void> _deleteComputer(Computer computer) async {
    if (computer.id == null) {
      _showMessage('La computadora no tiene id');
      return;
    }

    final confirm = await showDialog<bool>(
      context: context,
      builder: (_) => AlertDialog(
        title: const Text('Eliminar'),
        content: Text(
          '¿Seguro que deseas eliminar "${computer.nombre}" de la lista?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(context, true),
            child: const Text('ELIMINAR'),
          ),
        ],
      ),
    );

    if (confirm != true) return;

    final notifier = context.read<ComputerNotifier>();
    await notifier.deleteComputer(computer.id!);
    if (notifier.errorMessage == null) {
      _showMessage('Computadora eliminada');
    }
  }

  @override
  Widget build(BuildContext context) {
    final notifier = context.watch<ComputerNotifier>();
    final computers = notifier.computers;
    final isLoading = notifier.isLoading;
    final errorMessage = notifier.errorMessage;

    Widget body;

    if (isLoading && computers.isEmpty) {
      body = const Center(child: CircularProgressIndicator());
    } else if (errorMessage != null && computers.isEmpty) {
      body = Center(child: Text(errorMessage));
    } else if (computers.isEmpty) {
      body = const Center(child: Text('No hay computadoras registradas'));
    } else {
      body = RefreshIndicator(
        onRefresh: () => notifier.loadComputers(),
        child: ListView.builder(
          itemCount: computers.length,
          itemBuilder: (context, index) {
            final comp = computers[index];
            return Card(
              child: ListTile(
                title: Text(comp.nombre),
                subtitle: Text(
                  'Marca: ${comp.marca}\nPrecio: \$${comp.precio.toStringAsFixed(2)}',
                ),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: const Icon(Icons.edit),
                      onPressed: () => _showComputerForm(computer: comp),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete),
                      onPressed: () => _deleteComputer(comp),
                    ),
                  ],
                ),
              ),
            );
          },
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD API Computadoras'),
        centerTitle: true,
      ),
      body: body,
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showComputerForm(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }
}
