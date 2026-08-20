import 'dart:typed_data';
import 'dart:io';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import '../models/insumo.dart';

class PdfService {
  Future<Uint8List> generarPDF({
    required List<Insumo> insumos,
    required Map<String, Map<String, dynamic>> valores,
    required String paramedico,
    required String unidad,
    required DateTime fecha,
  }) async {
    final pdf = pw.Document();

    Map<String, List<Insumo>> agrupados = {};
    for (var insumo in insumos) {
      if (!agrupados.containsKey(insumo.seccion)) {
        agrupados[insumo.seccion] = [];
      }
      agrupados[insumo.seccion]!.add(insumo);
    }

    pdf.addPage(
      pw.Page(
        pageFormat: PdfPageFormat.a4,
        margin: const pw.EdgeInsets.all(20),
        build: (context) {
          return pw.Column(
            crossAxisAlignment: pw.CrossAxisAlignment.start,
            children: [
              pw.Center(
                child: pw.Column(
                  children: [
                    pw.Text(
                      'COORDINACIÓN NACIONAL DE ATENCIÓN PRE HOSPITALARIA Y UNIDADES MÓVILES',
                      style: pw.TextStyle(fontSize: 12, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      'INSPECCIÓN DIARIA AMBULANCIA SOPORTE VITAL AVANZADO',
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 8),
                    pw.Text(
                      'UNIDAD IESS: CENTRO DE SALUD B QUININDÉ    N° DE AMBULANCIA: $unidad    FECHA: ${fecha.day}/${fecha.month}/${fecha.year}',
                      style: const pw.TextStyle(fontSize: 10),
                      textAlign: pw.TextAlign.center,
                    ),
                    pw.SizedBox(height: 16),
                  ],
                ),
              ),

              ...agrupados.keys.map((seccion) {
                final items = agrupados[seccion]!;
                return pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      seccion,
                      style: pw.TextStyle(fontSize: 10, fontWeight: pw.FontWeight.bold),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Table(
                      border: pw.TableBorder.all(width: 0.5),
                      columnWidths: {
                        0: const pw.FixedColumnWidth(30),
                        1: const pw.FlexColumnWidth(),
                        2: const pw.FixedColumnWidth(30),
                        3: const pw.FixedColumnWidth(30),
                        4: const pw.FixedColumnWidth(30),
                        5: const pw.FixedColumnWidth(30),
                        6: const pw.FixedColumnWidth(60),
                      },
                      children: [
                        pw.TableRow(
                          children: [
                            _headerCell('Cód.'),
                            _headerCell('Ítem'),
                            _headerCell('Ideal'),
                            _headerCell('C'),
                            _headerCell('E'),
                            _headerCell('I'),
                            _headerCell('Obs.'),
                          ],
                        ),
                        ...items.map((insumo) {
                          final id = insumo.id!;
                          final c = valores['cantidadReal']?[id] ?? 0;
                          final e = valores['egreso']?[id] ?? 0;
                          final i = valores['reposicion']?[id] ?? 0;
                          final obs = valores['observacion']?[id] ?? '';
                          return pw.TableRow(
                            children: [
                              _cell(insumo.codigo),
                              _cell(insumo.nombre),
                              _cell(insumo.cantidadIdeal.toString()),
                              _cell(c.toString()),
                              _cell(e.toString()),
                              _cell(i.toString()),
                              _cell(obs),
                            ],
                          );
                        }).toList(),
                      ],
                    ),
                    pw.SizedBox(height: 16),
                  ],
                );
              }).toList(),

              pw.Divider(),
              pw.SizedBox(height: 16),
              pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Column(
                    children: [
                      pw.Text('PARAMÉDICO SALIENTE: $paramedico'),
                      pw.SizedBox(height: 8),
                      pw.Text('_______________________________________', style: const pw.TextStyle(fontSize: 12)),
                      pw.Text('FIRMA Y SELLO', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                  pw.Column(
                    children: [
                      pw.Text('PARAMÉDICO ENTRANTE: _____________________________'),
                      pw.SizedBox(height: 8),
                      pw.Text('_______________________________________', style: const pw.TextStyle(fontSize: 12)),
                      pw.Text('FIRMA Y SELLO', style: const pw.TextStyle(fontSize: 10)),
                    ],
                  ),
                ],
              ),
              pw.SizedBox(height: 16),
              pw.Text(
                'VERSIÓN 01-2026',
                style: const pw.TextStyle(fontSize: 10, fontStyle: pw.FontStyle.italic),
              ),
            ],
          );
        },
      ),
    );

    return pdf.save();
  }

  pw.Widget _headerCell(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      color: PdfColors.grey300,
      child: pw.Text(
        text,
        style: pw.TextStyle(fontSize: 8, fontWeight: pw.FontWeight.bold),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  pw.Widget _cell(String text) {
    return pw.Container(
      padding: const pw.EdgeInsets.all(4),
      child: pw.Text(
        text,
        style: const pw.TextStyle(fontSize: 8),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  Future<bool> imprimirPDF(Uint8List pdfBytes) async {
    try {
      await Printing.sharePdf(
        bytes: pdfBytes,
        filename: 'checklist_${DateTime.now().millisecondsSinceEpoch}.pdf',
      );
      return true;
    } catch (e) {
      print('Error al compartir PDF: $e');
      return false;
    }
  }
}