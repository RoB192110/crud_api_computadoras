import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../domain/computer.dart';
import '../../domain/category.dart';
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
      notifier.loadCategories();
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

  String _getCategoryName(List<Category> categories, String? categoriaId) {
    if (categoriaId == null) return 'Sin categoría';
    for (final cat in categories) {
      if (cat.id == categoriaId) return cat.nombre;
    }
    return 'Sin categoría';
  }

  void _showComputerForm({Computer? computer}) {
    final notifier = context.read<ComputerNotifier>();
    final categories = notifier.categories;

    final bool isEditing = computer != null;

    if (isEditing) {
      _nombreController.text = computer.nombre;
      _marcaController.text = computer.marca;
      _precioController.text = computer.precio.toString();
    } else {
      _nombreController.clear();
      _marcaController.clear();
      _precioController.clear();
    }

    String? selectedCategoryId =
        computer?.categoriaId ?? notifier.selectedCategoryId;

    showDialog(
      context: context,
      builder: (dialogContext) {
        return Dialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(24),
          ),
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 420),
            child: Padding(
              padding: const EdgeInsets.all(20),
              child: SingleChildScrollView(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      isEditing ? 'Editar computadora' : 'Nueva computadora',
                      style: Theme.of(context).textTheme.titleLarge?.copyWith(
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const SizedBox(height: 16),
                    TextField(
                      controller: _nombreController,
                      decoration: const InputDecoration(
                        labelText: 'Nombre',
                        prefixIcon: Icon(Icons.laptop_mac),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _marcaController,
                      decoration: const InputDecoration(
                        labelText: 'Marca',
                        prefixIcon: Icon(Icons.memory),
                      ),
                    ),
                    const SizedBox(height: 12),
                    TextField(
                      controller: _precioController,
                      keyboardType: const TextInputType.numberWithOptions(
                        decimal: true,
                      ),
                      decoration: const InputDecoration(
                        labelText: 'Precio',
                        prefixIcon: Icon(Icons.attach_money),
                      ),
                    ),
                    const SizedBox(height: 12),
                    DropdownButtonFormField<String?>(
                      value: selectedCategoryId,
                      decoration: const InputDecoration(
                        labelText: 'Categoría',
                        prefixIcon: Icon(Icons.category),
                      ),
                      items: [
                        const DropdownMenuItem<String?>(
                          value: null,
                          child: Text('Sin categoría'),
                        ),
                        ...categories.map(
                          (c) => DropdownMenuItem<String?>(
                            value: c.id,
                            child: Text(c.nombre),
                          ),
                        ),
                      ],
                      onChanged: (value) {
                        selectedCategoryId = value;
                      },
                    ),
                    const SizedBox(height: 24),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.end,
                      children: [
                        TextButton(
                          onPressed: () => Navigator.pop(dialogContext),
                          child: const Text('CANCELAR'),
                        ),
                        const SizedBox(width: 8),
                        FilledButton(
                          onPressed: () async {
                            final nombre = _nombreController.text.trim();
                            final marca = _marcaController.text.trim();
                            final precioText = _precioController.text.trim();

                            if (nombre.isEmpty ||
                                marca.isEmpty ||
                                precioText.isEmpty) {
                              _showMessage('Todos los campos son obligatorios');
                              return;
                            }

                            final double? precio = double.tryParse(precioText);
                            if (precio == null) {
                              _showMessage('Precio inválido');
                              return;
                            }

                            if (isEditing) {
                              final updated = Computer(
                                id: computer.id,
                                nombre: nombre,
                                marca: marca,
                                precio: precio,
                                categoriaId: selectedCategoryId,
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
                                categoriaId: selectedCategoryId,
                              );
                              await notifier.addComputer(newComputer);
                              if (notifier.errorMessage == null) {
                                _showMessage('Computadora creada');
                              }
                            }

                            if (mounted) {
                              Navigator.pop(dialogContext);
                            }
                          },
                          child: Text(isEditing ? 'GUARDAR' : 'CREAR'),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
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
        title: const Text('Eliminar computadora'),
        content: Text('¿Seguro que deseas eliminar "${computer.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context, false),
            child: const Text('CANCELAR'),
          ),
          FilledButton.tonal(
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
    final categories = notifier.categories;
    final isLoading = notifier.isLoading;
    final errorMessage = notifier.errorMessage;

    return Scaffold(
      appBar: AppBar(
        title: const Text('CRUD API Computadoras'),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: 'Recargar',
            onPressed: () {
              notifier.loadComputers();
              notifier.loadCategories();
            },
            icon: const Icon(Icons.refresh),
          ),
        ],
      ),
      body: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: [
              const Color.fromARGB(255, 29, 14, 14),
              const Color.fromARGB(255, 24, 14, 14),
            ],
            begin: Alignment.topCenter,
            end: Alignment.bottomCenter,
          ),
        ),
        child: SafeArea(
          child: Padding(
            padding: const EdgeInsets.all(12),
            child: Column(
              children: [
                _CategoryFilterBar(notifier: notifier),
                const SizedBox(height: 12),
                Expanded(
                  child: Builder(
                    builder: (context) {
                      if (isLoading && computers.isEmpty) {
                        return const Center(child: CircularProgressIndicator());
                      }
                      if (errorMessage != null && computers.isEmpty) {
                        return Center(child: Text(errorMessage));
                      }
                      if (computers.isEmpty) {
                        return const Center(
                          child: Text('No hay computadoras registradas'),
                        );
                      }

                      return RefreshIndicator(
                        onRefresh: () async {
                          await notifier.loadComputers();
                          await notifier.loadCategories();
                        },
                        child: ListView.builder(
                          physics: const BouncingScrollPhysics(),
                          itemCount: computers.length,
                          itemBuilder: (context, index) {
                            final comp = computers[index];
                            final categoriaNombre = _getCategoryName(
                              categories,
                              comp.categoriaId,
                            );

                            return Card(
                              margin: const EdgeInsets.symmetric(
                                horizontal: 4,
                                vertical: 6,
                              ),
                              child: ListTile(
                                contentPadding: const EdgeInsets.symmetric(
                                  horizontal: 16,
                                  vertical: 10,
                                ),
                                title: Text(
                                  comp.nombre,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                                subtitle: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const SizedBox(height: 4),
                                    Text('Marca: ${comp.marca}'),
                                    const SizedBox(height: 2),
                                    Text(
                                      'Precio: \$${comp.precio.toStringAsFixed(2)}',
                                      style: const TextStyle(
                                        fontWeight: FontWeight.w600,
                                      ),
                                    ),
                                    const SizedBox(height: 6),
                                    Row(
                                      children: [
                                        Icon(
                                          Icons.category,
                                          size: 16,
                                          color: Colors.grey.shade600,
                                        ),
                                        const SizedBox(width: 4),
                                        Text(
                                          categoriaNombre,
                                          style: TextStyle(
                                            fontSize: 12,
                                            color: Colors.grey.shade700,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ],
                                ),
                                trailing: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    IconButton(
                                      tooltip: 'Editar',
                                      icon: const Icon(Icons.edit),
                                      onPressed: () =>
                                          _showComputerForm(computer: comp),
                                    ),
                                    IconButton(
                                      tooltip: 'Eliminar',
                                      icon: const Icon(Icons.delete_outline),
                                      onPressed: () => _deleteComputer(comp),
                                    ),
                                  ],
                                ),
                              ),
                            );
                          },
                        ),
                      );
                    },
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showComputerForm(),
        icon: const Icon(Icons.add),
        label: const Text('Agregar'),
      ),
    );
  }
}

/// Barra superior para filtrar por categoría
class _CategoryFilterBar extends StatelessWidget {
  final ComputerNotifier notifier;

  const _CategoryFilterBar({required this.notifier});

  @override
  Widget build(BuildContext context) {
    final categories = notifier.categories;
    final selected = notifier.selectedCategoryId;

    return Card(
      elevation: 1,
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
        child: Row(
          children: [
            const Icon(Icons.filter_list),
            const SizedBox(width: 8),
            Expanded(
              child: DropdownButtonFormField<String?>(
                value: selected,
                decoration: const InputDecoration(
                  border: InputBorder.none,
                  labelText: 'Filtrar por categoría',
                ),
                isDense: true,
                items: [
                  const DropdownMenuItem<String?>(
                    value: null,
                    child: Text('Todas las categorías'),
                  ),
                  ...categories.map(
                    (c) => DropdownMenuItem<String?>(
                      value: c.id,
                      child: Text(c.nombre),
                    ),
                  ),
                ],
                onChanged: (value) {
                  notifier.setSelectedCategoryId(value);
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
