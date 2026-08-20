import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import '../../models/insumo.dart';
import '../../services/insumo_service.dart';
import '../../services/pdf_service.dart';

class ChecklistScreen extends StatefulWidget {
  const ChecklistScreen({super.key});

  @override
  State<ChecklistScreen> createState() => _ChecklistScreenState();
}

class _ChecklistScreenState extends State<ChecklistScreen> {
  final InsumoService _insumoService = InsumoService();
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;
  final PdfService _pdfService = PdfService();

  Map<String, int> _cantidadReal = {};
  Map<String, int> _egreso = {};
  Map<String, int> _reposicion = {};
  Map<String, String> _observacion = {};

  bool _isLoading = false;

  void _mostrarAyudaSiglas() {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Significado de las siglas'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: const [
            Text('• **C** = Cantidad Real (lo que encontraste en la ambulancia)'),
            SizedBox(height: 8),
            Text('• **E** = Egreso (lo que gastaste durante la guardia)'),
            SizedBox(height: 8),
            Text('• **I** = Reposición (lo que repusiste de la bodega)'),
            SizedBox(height: 8),
            Text('• **T** = Total (C - E + I)'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Entendido'),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Checklist de Ambulancia'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.help_outline),
            onPressed: _mostrarAyudaSiglas,
            tooltip: 'Significado de siglas',
          ),
          IconButton(
            icon: const Icon(Icons.picture_as_pdf),
            onPressed: _isLoading ? null : _generarPDF,
            tooltip: 'Generar PDF',
          ),
          IconButton(
            icon: const Icon(Icons.save),
            onPressed: _isLoading ? null : _enviarReporte,
            tooltip: 'Guardar Reporte',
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
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.inventory_2, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay insumos registrados',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'El administrador debe cargar el checklist primero',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          for (var insumo in insumos) {
            if (!_cantidadReal.containsKey(insumo.id)) {
              _cantidadReal[insumo.id!] = 0;
            }
            if (!_egreso.containsKey(insumo.id)) {
              _egreso[insumo.id!] = 0;
            }
            if (!_reposicion.containsKey(insumo.id)) {
              _reposicion[insumo.id!] = 0;
            }
            if (!_observacion.containsKey(insumo.id)) {
              _observacion[insumo.id!] = '';
            }
          }

          Map<String, List<Insumo>> agrupados = {};
          for (var insumo in insumos) {
            if (!agrupados.containsKey(insumo.seccion)) {
              agrupados[insumo.seccion] = [];
            }
            agrupados[insumo.seccion]!.add(insumo);
          }

          // CORRECCIÓN: Envolver en un Column y un Expanded para que ocupe todo el alto
          return Column(
            children: [
              // Barra de progreso rápida (opcional)
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 8),
                color: Colors.grey.shade100,
                child: Row(
                  children: [
                    const Icon(Icons.info_outline, size: 18, color: Colors.grey),
                    const SizedBox(width: 8),
                    const Text('Desliza hacia abajo para ver más'),
                    const Spacer(),
                    Text(
                      '${agrupados.keys.length} secciones',
                      style: const TextStyle(fontSize: 12, color: Colors.grey),
                    ),
                  ],
                ),
              ),
              // Lista de secciones con scroll vertical
              Expanded(
                child: ListView.builder(
                  padding: const EdgeInsets.all(8),
                  itemCount: agrupados.keys.length,
                  itemBuilder: (context, index) {
                    String seccion = agrupados.keys.elementAt(index);
                    List<Insumo> items = agrupados[seccion]!;

                    return Card(
                      margin: const EdgeInsets.symmetric(vertical: 6),
                      elevation: 2,
                      child: ExpansionTile(
                        initiallyExpanded: true,
                        title: Text(
                          seccion,
                          style: const TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 15,
                            color: Color(0xFF003366),
                          ),
                        ),
                        // Aquí es clave: el hijo debe ser un Container con un ancho fijo
                        // para que el SingleChildScrollView funcione correctamente
                        children: [
                          Container(
                            width: double.infinity,
                            padding: const EdgeInsets.all(8),
                            child: SingleChildScrollView(
                              scrollDirection: Axis.horizontal,
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  // Cabecera
                                  Container(
                                    color: const Color(0xFF003366),
                                    padding: const EdgeInsets.symmetric(vertical: 8, horizontal: 4),
                                    child: Row(
                                      children: const [
                                        SizedBox(width: 50, child: Text('Código', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 120, child: Text('Ítem', style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 40, child: Text('Ideal', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 50, child: Text('C', textAlign: TextAlign.center, style: TextStyle(color: Colors.yellow, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 50, child: Text('E', textAlign: TextAlign.center, style: TextStyle(color: Colors.orange, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 50, child: Text('I', textAlign: TextAlign.center, style: TextStyle(color: Colors.lightGreenAccent, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 50, child: Text('T', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                        SizedBox(width: 80, child: Text('Obs.', textAlign: TextAlign.center, style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold))),
                                      ],
                                    ),
                                  ),
                                  // Filas
                                  ...items.map((insumo) {
                                    final id = insumo.id!;
                                    final total = (_cantidadReal[id] ?? 0) - (_egreso[id] ?? 0) + (_reposicion[id] ?? 0);

                                    return Container(
                                      color: items.indexOf(insumo) % 2 == 0 ? Colors.grey.shade50 : Colors.white,
                                      padding: const EdgeInsets.symmetric(vertical: 4),
                                      child: Row(
                                        children: [
                                          SizedBox(
                                            width: 50,
                                            child: Text(
                                              insumo.codigo,
                                              style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 120,
                                            child: Text(
                                              insumo.nombre,
                                              style: const TextStyle(fontSize: 12),
                                              overflow: TextOverflow.ellipsis,
                                            ),
                                          ),
                                          SizedBox(
                                            width: 40,
                                            child: Text(
                                              insumo.cantidadIdeal.toString(),
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 12),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 50,
                                            child: TextFormField(
                                              initialValue: _cantidadReal[id]?.toString() ?? '0',
                                              keyboardType: TextInputType.number,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 12),
                                              decoration: const InputDecoration(
                                                border: OutlineInputBorder(),
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  _cantidadReal[id] = int.tryParse(value) ?? 0;
                                                });
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 50,
                                            child: TextFormField(
                                              initialValue: _egreso[id]?.toString() ?? '0',
                                              keyboardType: TextInputType.number,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 12),
                                              decoration: const InputDecoration(
                                                border: OutlineInputBorder(),
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  _egreso[id] = int.tryParse(value) ?? 0;
                                                });
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 50,
                                            child: TextFormField(
                                              initialValue: _reposicion[id]?.toString() ?? '0',
                                              keyboardType: TextInputType.number,
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 12),
                                              decoration: const InputDecoration(
                                                border: OutlineInputBorder(),
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  _reposicion[id] = int.tryParse(value) ?? 0;
                                                });
                                              },
                                            ),
                                          ),
                                          SizedBox(
                                            width: 50,
                                            child: Text(
                                              total.toString(),
                                              textAlign: TextAlign.center,
                                              style: TextStyle(
                                                fontSize: 12,
                                                fontWeight: FontWeight.bold,
                                                color: total < 0 ? Colors.red : Colors.black87,
                                              ),
                                            ),
                                          ),
                                          SizedBox(
                                            width: 80,
                                            child: TextFormField(
                                              initialValue: _observacion[id] ?? '',
                                              textAlign: TextAlign.center,
                                              style: const TextStyle(fontSize: 12),
                                              decoration: const InputDecoration(
                                                border: OutlineInputBorder(),
                                                isDense: true,
                                                contentPadding: EdgeInsets.symmetric(vertical: 2, horizontal: 2),
                                              ),
                                              onChanged: (value) {
                                                setState(() {
                                                  _observacion[id] = value;
                                                });
                                              },
                                            ),
                                          ),
                                        ],
                                      ),
                                    );
                                  }).toList(),
                                ],
                              ),
                            ),
                          ),
                        ],
                      ),
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
      bottomNavigationBar: Container(
        padding: const EdgeInsets.all(16),
        color: Colors.grey.shade100,
        child: Row(
          children: [
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _generarPDF,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.blue,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: const Icon(Icons.picture_as_pdf, color: Colors.white),
                label: const Text(
                  'GENERAR PDF',
                  style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                ),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: ElevatedButton.icon(
                onPressed: _isLoading ? null : _enviarReporte,
                style: ElevatedButton.styleFrom(
                  backgroundColor: Colors.green,
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12),
                  ),
                ),
                icon: _isLoading
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(color: Colors.white, strokeWidth: 2),
                      )
                    : const Icon(Icons.save, color: Colors.white),
                label: _isLoading
                    ? const Text(
                        'Guardando...',
                        style: TextStyle(color: Colors.white),
                      )
                    : const Text(
                        'GUARDAR REPORTE',
                        style: TextStyle(color: Colors.white, fontWeight: FontWeight.bold),
                      ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =================== FUNCIONES ===================

  Future<void> _enviarReporte() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debes iniciar sesión'), backgroundColor: Colors.red),
        );
        setState(() => _isLoading = false);
        return;
      }

      final insumos = await _insumoService.getInsumos().first;
      Map<String, dynamic> reporte = {
        'uid': user.uid,
        'email': user.email,
        'fecha': FieldValue.serverTimestamp(),
        'detalles': insumos.map((insumo) {
          final id = insumo.id!;
          return {
            'codigo': insumo.codigo,
            'nombre': insumo.nombre,
            'seccion': insumo.seccion,
            'cantidadIdeal': insumo.cantidadIdeal,
            'cantidadReal': _cantidadReal[id] ?? 0,
            'egreso': _egreso[id] ?? 0,
            'reposicion': _reposicion[id] ?? 0,
            'observacion': _observacion[id] ?? '',
            'total': (_cantidadReal[id] ?? 0) - (_egreso[id] ?? 0) + (_reposicion[id] ?? 0),
          };
        }).toList(),
      };

      await _firestore.collection('reportes_checklist').add(reporte);
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('✅ Reporte guardado en la nube'), backgroundColor: Colors.green),
      );
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
      );
    }
    setState(() => _isLoading = false);
  }

  Future<void> _generarPDF() async {
    setState(() => _isLoading = true);
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('Debes iniciar sesión'), backgroundColor: Colors.red),
        );
        setState(() => _isLoading = false);
        return;
      }

      final insumos = await _insumoService.getInsumos().first;
      final pdfBytes = await _pdfService.generarPDF(
        insumos: insumos,
        valores: {
          'cantidadReal': _cantidadReal,
          'egreso': _egreso,
          'reposicion': _reposicion,
          'observacion': _observacion,
        },
        paramedico: user.displayName ?? user.email ?? 'Paramédico',
        unidad: 'IESS IVECO QUININDÉ',
        fecha: DateTime.now(),
      );

      final success = await _pdfService.imprimirPDF(pdfBytes);
      if (success && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(content: Text('✅ PDF generado y descargado'), backgroundColor: Colors.green),
        );
      }
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al generar PDF: $e'), backgroundColor: Colors.red),
      );
    }
    setState(() => _isLoading = false);
  }
}