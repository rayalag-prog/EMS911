import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import 'detalle_reporte.dart';

class ReportesLista extends StatefulWidget {
  const ReportesLista({super.key});

  @override
  State<ReportesLista> createState() => _ReportesListaState();
}

class _ReportesListaState extends State<ReportesLista> {
  String _filtro = 'todos'; // 'todos', 'hoy', 'semana'

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Reportes de Checklist'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          PopupMenuButton<String>(
            icon: const Icon(Icons.filter_list),
            onSelected: (value) {
              setState(() {
                _filtro = value;
              });
            },
            itemBuilder: (context) => [
              const PopupMenuItem(value: 'todos', child: Text('Todos')),
              const PopupMenuItem(value: 'hoy', child: Text('De hoy')),
              const PopupMenuItem(value: 'semana', child: Text('Última semana')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<QuerySnapshot>(
        stream: _getStream(),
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

          final docs = snapshot.data?.docs ?? [];

          if (docs.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.assignment, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text(
                    'No hay reportes',
                    style: TextStyle(fontSize: 18, color: Colors.grey),
                  ),
                  SizedBox(height: 8),
                  Text(
                    'Los paramédicos aún no han enviado checklists',
                    style: TextStyle(fontSize: 14, color: Colors.grey),
                  ),
                ],
              ),
            );
          }

          return ListView.builder(
            padding: const EdgeInsets.all(8),
            itemCount: docs.length,
            itemBuilder: (context, index) {
              final data = docs[index].data() as Map<String, dynamic>;
              final id = docs[index].id;
              final fecha = (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
              final email = data['email'] ?? 'Desconocido';
              final totalItems = data['totalItems'] ?? 0;
              final itemsOk = data['itemsOk'] ?? 0;
              final tieneFallas = data['tieneFallas'] ?? false;

              return Card(
                margin: const EdgeInsets.symmetric(vertical: 4, horizontal: 8),
                elevation: 2,
                child: ListTile(
                  leading: CircleAvatar(
                    backgroundColor: tieneFallas ? Colors.red.shade100 : Colors.green.shade100,
                    child: Icon(
                      tieneFallas ? Icons.warning : Icons.check,
                      color: tieneFallas ? Colors.red : Colors.green,
                    ),
                  ),
                  title: Text(
                    email,
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                  subtitle: Text(
                    '${DateFormat('dd/MM/yyyy HH:mm').format(fecha)} · ${itemsOk}/$totalItems OK',
                  ),
                  trailing: const Icon(Icons.arrow_forward_ios, size: 16),
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => DetalleReporte(
                          reporteId: id,
                          data: data,
                        ),
                      ),
                    );
                  },
                ),
              );
            },
          );
        },
      ),
    );
  }

  Stream<QuerySnapshot> _getStream() {
    Query query = FirebaseFirestore.instance
        .collection('reportes_checklist')
        .orderBy('fecha', descending: true);

    if (_filtro == 'hoy') {
      final hoy = DateTime.now();
      final inicioDia = DateTime(hoy.year, hoy.month, hoy.day);
      final finDia = inicioDia.add(const Duration(days: 1));
      query = query
          .where('fecha', isGreaterThanOrEqualTo: inicioDia)
          .where('fecha', isLessThan: finDia);
    } else if (_filtro == 'semana') {
      final hoy = DateTime.now();
      final inicioSemana = hoy.subtract(const Duration(days: 7));
      query = query.where('fecha', isGreaterThanOrEqualTo: inicioSemana);
    }

    return query.snapshots();
  }
}