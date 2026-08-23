import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'dart:html' as html; // Solo para web
import '../../models/horario.dart';
import '../../services/horario_service.dart';
import '../../services/exportar_calendario.dart';

class MiHorario extends StatefulWidget {
  const MiHorario({super.key});

  @override
  State<MiHorario> createState() => _MiHorarioState();
}

class _MiHorarioState extends State<MiHorario> {
  final HorarioService _horarioService = HorarioService();
  String? _nombreUsuario;

  @override
  void initState() {
    super.initState();
    _cargarNombreUsuario();
  }

  Future<void> _cargarNombreUsuario() async {
    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;
    try {
      final doc = await FirebaseFirestore.instance
          .collection('usuarios')
          .doc(user.uid)
          .get();
      if (doc.exists) {
        setState(() {
          _nombreUsuario = doc['nombre'] ?? user.email?.split('@').first;
        });
      } else {
        setState(() {
          _nombreUsuario = user.email?.split('@').first;
        });
      }
    } catch (e) {
      setState(() {
        _nombreUsuario = user.email?.split('@').first;
      });
    }
  }

  /// Exportar a Google Calendar
  void _exportarGoogle(Horario horario) {
    final url = ExportarCalendario.generarEnlaceGoogle(horario, _nombreUsuario!);
    if (url.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay turnos para exportar'), backgroundColor: Colors.orange),
      );
      return;
    }
    html.window.open(url, '_blank');
  }

  /// Descargar archivo .ics
  void _descargarICS(Horario horario) {
    final ics = ExportarCalendario.generarICS(horario, _nombreUsuario!);
    final blob = html.Blob([ics], 'text/calendar');
    final url = html.Url.createObjectUrl(blob);
    html.AnchorElement(href: url)
      ..setAttribute('download', 'horario_${horario.mes}_${horario.anio}.ics')
      ..click();
    html.Url.revokeObjectUrl(url);
  }

  @override
  Widget build(BuildContext context) {
    if (_nombreUsuario == null) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    return Scaffold(
      appBar: AppBar(
        title: const Text('Mi Horario'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          // Botón de exportación (se muestra solo cuando hay horario)
          PopupMenuButton<String>(
            icon: const Icon(Icons.more_vert),
            onSelected: (value) {
              // Se maneja desde el StreamBuilder
            },
            itemBuilder: (context) => const [
              PopupMenuItem(value: 'google', child: Text('Exportar a Google Calendar')),
              PopupMenuItem(value: 'ics', child: Text('Descargar .ics (para Notion, Outlook)')),
            ],
          ),
        ],
      ),
      body: StreamBuilder<List<Horario>>(
        stream: _horarioService.getHorariosPorNombre(_nombreUsuario!),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  const Icon(Icons.error_outline, size: 60, color: Colors.red),
                  const SizedBox(height: 16),
                  Text('Error: ${snapshot.error}'),
                ],
              ),
            );
          }
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }
          final horarios = snapshot.data ?? [];
          if (horarios.isEmpty) {
            return const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.calendar_month, size: 80, color: Colors.grey),
                  SizedBox(height: 16),
                  Text('No hay horario asignado', style: TextStyle(fontSize: 18, color: Colors.grey)),
                  SizedBox(height: 8),
                  Text('El líder aún no ha subido tu horario', style: TextStyle(fontSize: 14, color: Colors.grey)),
                ],
              ),
            );
          }

          final horario = horarios.first;
          return Column(
            children: [
              // Botones de exportación en la parte superior
              Container(
                padding: const EdgeInsets.all(8),
                color: Colors.grey.shade100,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    ElevatedButton.icon(
                      onPressed: () => _exportarGoogle(horario),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.blue,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.calendar_today, color: Colors.white, size: 16),
                      label: const Text('Google Calendar', style: TextStyle(color: Colors.white)),
                    ),
                    const SizedBox(width: 8),
                    ElevatedButton.icon(
                      onPressed: () => _descargarICS(horario),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.green,
                        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
                      ),
                      icon: const Icon(Icons.download, color: Colors.white, size: 16),
                      label: const Text('Descargar .ics', style: TextStyle(color: Colors.white)),
                    ),
                  ],
                ),
              ),
              // El resto del horario
              Expanded(
                child: SingleChildScrollView(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Card(
                        elevation: 2,
                        child: Padding(
                          padding: const EdgeInsets.all(16),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Text('${horario.mes} - ${horario.anio}', style: const TextStyle(fontSize: 20, fontWeight: FontWeight.bold)),
                              Text('Ambulancia: ${horario.ambulancia}'),
                              Text('Función: ${horario.funcion}'),
                              Text('Guardia: ${horario.guardia}'),
                              Text('Total Horas: ${horario.totalHoras}h'),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(height: 16),
                      const Text('Días del mes', style: TextStyle(fontSize: 18, fontWeight: FontWeight.bold)),
                      const SizedBox(height: 8),
                      GridView.builder(
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 7,
                          childAspectRatio: 0.8,
                        ),
                        itemCount: 31,
                        itemBuilder: (context, index) {
                          int dia = index + 1;
                          String valor = horario.dias[dia] ?? 'L';
                          Color bgColor = Colors.white;
                          Color textColor = Colors.black;
                          if (valor == 'L') {
                            bgColor = Colors.green.shade100;
                            textColor = Colors.green.shade900;
                          } else if (valor == '24') {
                            bgColor = Colors.red.shade100;
                            textColor = Colors.red.shade900;
                          } else if (valor == '16') {
                            bgColor = Colors.orange.shade100;
                            textColor = Colors.orange.shade900;
                          } else if (valor == '12') {
                            bgColor = Colors.blue.shade100;
                            textColor = Colors.blue.shade900;
                          } else if (valor == '8') {
                            bgColor = Colors.purple.shade100;
                            textColor = Colors.purple.shade900;
                          }
                          return Card(
                            color: bgColor,
                            child: Center(
                              child: Column(
                                mainAxisAlignment: MainAxisAlignment.center,
                                children: [
                                  Text(dia.toString(), style: const TextStyle(fontWeight: FontWeight.bold, fontSize: 12)),
                                  Text(valor, style: TextStyle(fontWeight: FontWeight.bold, color: textColor, fontSize: 14)),
                                ],
                              ),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 16),
                      Wrap(
                        spacing: 8,
                        children: [
                          _buildLeyenda('L', 'Libre', Colors.green),
                          _buildLeyenda('24', 'Guardia 24h', Colors.red),
                          _buildLeyenda('16', 'Velada', Colors.orange),
                          _buildLeyenda('12', 'Media', Colors.blue),
                          _buildLeyenda('8', 'Normal', Colors.purple),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildLeyenda(String codigo, String descripcion, Color color) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(width: 16, height: 16, color: color.withOpacity(0.3),
          child: Center(child: Text(codigo, style: TextStyle(fontSize: 10, fontWeight: FontWeight.bold, color: color)))),
        const SizedBox(width: 4),
        Text(descripcion, style: const TextStyle(fontSize: 10)),
      ],
    );
  }
}