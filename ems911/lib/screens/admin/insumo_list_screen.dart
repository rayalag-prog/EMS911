import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/insumo.dart';
import '../../services/insumo_service.dart';
import 'insumo_form_screen.dart';

class InsumoListScreen extends StatefulWidget {
  const InsumoListScreen({super.key});

  @override
  State<InsumoListScreen> createState() => _InsumoListScreenState();
}

class _InsumoListScreenState extends State<InsumoListScreen> {
  final InsumoService _insumoService = InsumoService();

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Gestión de Insumos'),
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.add),
            onPressed: () async {
              final result = await Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => const InsumoFormScreen(),
                ),
              );
              if (result == true) {
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('✅ Insumo agregado correctamente'),
                    backgroundColor: Colors.green,
                  ),
                );
              }
            },
          ),
        ],
      ),
      body: StreamBuilder<List<Insumo>>(
        stream: _insumoService.getInsumos(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                  ElevatedButton(
                    onPressed: () => setState(() {}),
                    child: const Text('Reintentar'),
                  ),
                ],
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final insumos = snapshot.data ?? [];

          if (insumos.isEmpty) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.inventory_2, size: 80, color: Colors.grey),
                  const SizedBox(height: 16),
                  const Text(
                    'No hay insumos registrados',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  const SizedBox(height: 8),
                  const Text(
                    'Presiona el botón "+" para agregar uno',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: insumos.length,
            itemBuilder: (context, index) {
              final insumo = insumos[index];
              final bool bajoStock = insumo.stockActual < insumo.stockIdeal;

              return Card(
                elevation: 2,
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: bajoStock ? Colors.orange.shade100 : Colors.green.shade100,
                    child: Icon(
                      bajoStock ? Icons.warning_amber : Icons.check_circle,
                      color: bajoStock ? Colors.orange : Colors.green,
                    ),
                  ),
                  title: Text(
                    insumo.nombre,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Categoría: ${insumo.categoria}'),
                      Text(
                        'Stock: ${insumo.stockActual} / ${insumo.stockIdeal} ${insumo.unidad}',
                        style: TextStyle(
                          color: bajoStock ? Colors.orange.shade800 : Colors.black87,
                          fontWeight: bajoStock ? FontWeight.bold : FontWeight.normal,
                        ),
                      ),
                      if (insumo.observaciones != null && insumo.observaciones!.isNotEmpty)
                        Text(
                          '📝 ${insumo.observaciones}',
                          style: const TextStyle(fontSize: 12, color: Colors.grey),
                        ),
                    ],
                  ),
                  trailing: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      IconButton(
                        icon: const Icon(Icons.edit, color: Colors.blue),
                        onPressed: () async {
                          final result = await Navigator.push(
                            context,
                            MaterialPageRoute(
                              builder: (context) => InsumoFormScreen(
                                insumo: insumo,
                              ),
                            ),
                          );
                          if (result == true) {
                            ScaffoldMessenger.of(context).showSnackBar(
                              const SnackBar(
                                content: Text('✅ Insumo actualizado'),
                                backgroundColor: Colors.green,
                              ),
                            );
                          }
                        },
                      ),
                      IconButton(
                        icon: const Icon(Icons.delete, color: Colors.red),
                        onPressed: () {
                          _confirmarEliminar(context, insumo);
                        },
                      ),
                    ],
                  ),
                ),
              );
            },
          );
        },
      ),
    );
  }

  void _confirmarEliminar(BuildContext context, Insumo insumo) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Eliminar insumo'),
        content: Text('¿Estás seguro de eliminar "${insumo.nombre}"?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          ElevatedButton(
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            onPressed: () async {
              Navigator.pop(context);
              try {
                await _insumoService.deleteInsumo(insumo.id!);
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  const SnackBar(
                    content: Text('🗑️ Insumo eliminado'),
                    backgroundColor: Colors.red,
                  ),
                );
              } catch (e) {
                if (!mounted) return;
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('Error al eliminar: $e'),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: const Text('Eliminar'),
          ),
        ],
      ),
    );
  }
}