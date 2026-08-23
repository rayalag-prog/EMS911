import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart'; // 🔥 ESTA LÍNEA ES LA QUE FALTABA
import 'package:intl/intl.dart';

class DetalleReporte extends StatelessWidget {
  final String reporteId;
  final Map<String, dynamic> data;

  const DetalleReporte({
    super.key,
    required this.reporteId,
    required this.data,
  });

  @override
  Widget build(BuildContext context) {
    // Ahora Timestamp es reconocido
    final fecha = (data['fecha'] as Timestamp?)?.toDate() ?? DateTime.now();
    final email = data['email'] ?? 'Desconocido';
    final detalles = data['detalles'] as List<dynamic>? ?? [];
    final totalItems = data['totalItems'] ?? 0;
    final itemsOk = data['itemsOk'] ?? 0;
    final itemsFalla = data['itemsFalla'] ?? 0;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Detalle del Reporte'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Encabezado
            Card(
              elevation: 2,
              child: Padding(
                padding: const EdgeInsets.all(16),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        const Icon(Icons.person, color: Color(0xFF003366)),
                        const SizedBox(width: 8),
                        Text(
                          email,
                          style: const TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Row(
                      children: [
                        const Icon(Icons.calendar_today, size: 16, color: Colors.grey),
                        const SizedBox(width: 8),
                        Text(
                          DateFormat('dd/MM/yyyy HH:mm').format(fecha),
                          style: const TextStyle(color: Colors.grey),
                        ),
                      ],
                    ),
                    const SizedBox(height: 12),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceAround,
                      children: [
                        _buildBadge(
                          label: 'Total',
                          value: totalItems.toString(),
                          color: Colors.blue,
                        ),
                        _buildBadge(
                          label: 'OK',
                          value: itemsOk.toString(),
                          color: Colors.green,
                        ),
                        _buildBadge(
                          label: 'Fallas',
                          value: itemsFalla.toString(),
                          color: Colors.red,
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 16),

            // Lista de ítems
            const Text(
              'Detalle de Ítems',
              style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold),
            ),
            const SizedBox(height: 8),

            if (detalles.isEmpty)
              const Center(
                child: Text('No hay detalles disponibles'),
              )
            else
              ListView.builder(
                shrinkWrap: true,
                physics: const NeverScrollableScrollPhysics(),
                itemCount: detalles.length,
                itemBuilder: (context, index) {
                  final item = detalles[index] as Map<String, dynamic>;
                  final codigo = item['codigo'] ?? '';
                  final nombre = item['nombre'] ?? '';
                  final estado = item['estado'] ?? 'OK';
                  final observacion = item['observacion'] ?? '';
                  final isOk = estado == 'OK';

                  return Card(
                    margin: const EdgeInsets.symmetric(vertical: 2),
                    child: ListTile(
                      leading: CircleAvatar(
                        backgroundColor: isOk ? Colors.green.shade100 : Colors.red.shade100,
                        child: Icon(
                          isOk ? Icons.check : Icons.close,
                          color: isOk ? Colors.green : Colors.red,
                          size: 16,
                        ),
                      ),
                      title: Text(
                        '$codigo - $nombre',
                        style: const TextStyle(fontSize: 14),
                      ),
                      subtitle: observacion.isNotEmpty
                          ? Text(
                              'Obs: $observacion',
                              style: const TextStyle(fontSize: 12, color: Colors.grey),
                            )
                          : null,
                      trailing: Text(
                        estado,
                        style: TextStyle(
                          color: isOk ? Colors.green : Colors.red,
                          fontWeight: FontWeight.bold,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }

  Widget _buildBadge({
    required String label,
    required String value,
    required Color color,
  }) {
    return Column(
      children: [
        Text(
          value,
          style: TextStyle(fontSize: 24, fontWeight: FontWeight.bold, color: color),
        ),
        Text(
          label,
          style: const TextStyle(fontSize: 14, color: Colors.grey),
        ),
      ],
    );
  }
}