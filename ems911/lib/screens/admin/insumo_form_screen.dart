import 'package:flutter/material.dart';
import '../../models/insumo.dart';
import '../../services/insumo_service.dart';

class InsumoFormScreen extends StatefulWidget {
  final Insumo? insumo;

  const InsumoFormScreen({super.key, this.insumo});

  @override
  State<InsumoFormScreen> createState() => _InsumoFormScreenState();
}

class _InsumoFormScreenState extends State<InsumoFormScreen> {
  final _formKey = GlobalKey<FormState>();
  final InsumoService _insumoService = InsumoService();

  late TextEditingController _codigoController;
  late TextEditingController _nombreController;
  late TextEditingController _seccionController;
  late TextEditingController _cantidadIdealController;
  late TextEditingController _cantidadRealController;
  late TextEditingController _unidadController;
  late TextEditingController _observacionesController;

  bool _isLoading = false;

  @override
  void initState() {
    super.initState();
    _codigoController = TextEditingController(text: widget.insumo?.codigo ?? '');
    _nombreController = TextEditingController(text: widget.insumo?.nombre ?? '');
    _seccionController = TextEditingController(text: widget.insumo?.seccion ?? 'General');
    _cantidadIdealController = TextEditingController(
      text: widget.insumo?.cantidadIdeal.toString() ?? '0',
    );
    _cantidadRealController = TextEditingController(
      text: widget.insumo?.cantidadReal.toString() ?? '0',
    );
    _unidadController = TextEditingController(
      text: widget.insumo?.unidad ?? 'unidades',
    );
    _observacionesController = TextEditingController(
      text: widget.insumo?.observaciones ?? '',
    );
  }

  @override
  void dispose() {
    _codigoController.dispose();
    _nombreController.dispose();
    _seccionController.dispose();
    _cantidadIdealController.dispose();
    _cantidadRealController.dispose();
    _unidadController.dispose();
    _observacionesController.dispose();
    super.dispose();
  }

  Future<void> _guardar() async {
    if (!_formKey.currentState!.validate()) return;

    setState(() => _isLoading = true);

    try {
      final insumo = Insumo(
        id: widget.insumo?.id,
        codigo: _codigoController.text.trim(),
        nombre: _nombreController.text.trim(),
        seccion: _seccionController.text.trim(),
        cantidadIdeal: int.parse(_cantidadIdealController.text),
        cantidadReal: int.parse(_cantidadRealController.text),
        unidad: _unidadController.text.trim(),
        observaciones: _observacionesController.text.trim().isEmpty
            ? null
            : _observacionesController.text.trim(),
      );

      if (widget.insumo == null) {
        await _insumoService.addInsumo(insumo);
      } else {
        await _insumoService.updateInsumo(insumo);
      }

      if (!mounted) return;
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error al guardar: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }

    setState(() => _isLoading = false);
  }

  @override
  Widget build(BuildContext context) {
    final isEditing = widget.insumo != null;

    return Scaffold(
      appBar: AppBar(
        title: Text(isEditing ? 'Editar Insumo' : 'Nuevo Insumo'),
        backgroundColor: Colors.red.shade900,
        foregroundColor: Colors.white,
      ),
      body: Padding(
        padding: const EdgeInsets.all(20.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _codigoController,
                decoration: const InputDecoration(
                  labelText: 'Código (ej: M1, 8.1, A1) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.code),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa el código';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre del insumo *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.medical_services),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa el nombre del insumo';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _seccionController,
                decoration: const InputDecoration(
                  labelText: 'Sección/Categoría *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.category),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa una sección';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              Row(
                children: [
                  Expanded(
                    child: TextFormField(
                      controller: _cantidadIdealController,
                      decoration: const InputDecoration(
                        labelText: 'Cantidad Ideal *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.assignment),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requerido';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Número válido';
                        }
                        return null;
                      },
                    ),
                  ),
                  const SizedBox(width: 16),
                  Expanded(
                    child: TextFormField(
                      controller: _cantidadRealController,
                      decoration: const InputDecoration(
                        labelText: 'Stock Actual *',
                        border: OutlineInputBorder(),
                        prefixIcon: Icon(Icons.inventory),
                      ),
                      keyboardType: TextInputType.number,
                      validator: (value) {
                        if (value == null || value.isEmpty) {
                          return 'Requerido';
                        }
                        if (int.tryParse(value) == null) {
                          return 'Número válido';
                        }
                        return null;
                      },
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _unidadController,
                decoration: const InputDecoration(
                  labelText: 'Unidad (ej: unidades, ml, mg) *',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.scale),
                ),
                validator: (value) {
                  if (value == null || value.isEmpty) {
                    return 'Ingresa una unidad';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _observacionesController,
                decoration: const InputDecoration(
                  labelText: 'Observaciones (opcional)',
                  border: OutlineInputBorder(),
                  prefixIcon: Icon(Icons.note_add),
                ),
                maxLines: 3,
              ),
              const SizedBox(height: 30),
              SizedBox(
                width: double.infinity,
                height: 50,
                child: ElevatedButton(
                  onPressed: _isLoading ? null : _guardar,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.red.shade900,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: _isLoading
                      ? const CircularProgressIndicator(color: Colors.white)
                      : Text(
                          isEditing ? 'ACTUALIZAR INSUMO' : 'AGREGAR INSUMO',
                          style: const TextStyle(
                            color: Colors.white,
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}