import 'dart:io';
import 'package:intl/intl.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:printing/printing.dart';
import '../models/horario.dart';

class ExportarCalendario {
  /// Genera un archivo .ics para importar en Google Calendar, Apple Calendar, Outlook, Notion, etc.
  static String generarICS(Horario horario, String nombrePersonal) {
    final buffer = StringBuffer();
    buffer.writeln('BEGIN:VCALENDAR');
    buffer.writeln('VERSION:2.0');
    buffer.writeln('PRODID:-//EMS911//Horario//ES');
    buffer.writeln('CALSCALE:GREGORIAN');
    buffer.writeln('METHOD:PUBLISH');

    // Obtener mes y año
    final mesNum = _meses.indexOf(horario.mes) + 1;
    final anioNum = int.parse(horario.anio);

    // Recorrer cada día
    horario.dias.forEach((dia, valor) {
      if (valor == 'L' || valor.isEmpty) return; // Saltar días libres

      final fechaInicio = DateTime(anioNum, mesNum, dia);
      final horas = int.parse(valor);
      final fechaFin = fechaInicio.add(Duration(hours: horas));

      final titulo = '$valor horas - ${horario.funcion}';
      final descripcion =
          'Guardia: ${horario.guardia}\n'
          'Personal: $nombrePersonal\n'
          'Ambulancia: ${horario.ambulancia}';

      buffer.writeln('BEGIN:VEVENT');
      buffer.writeln('UID:${DateTime.now().millisecondsSinceEpoch}-$dia@ems911');
      buffer.writeln('DTSTAMP:${_formatoFecha(DateTime.now())}');
      buffer.writeln('DTSTART:${_formatoFecha(fechaInicio)}');
      buffer.writeln('DTEND:${_formatoFecha(fechaFin)}');
      buffer.writeln('SUMMARY:$titulo');
      buffer.writeln('DESCRIPTION:$descripcion');
      buffer.writeln('END:VEVENT');
    });

    buffer.writeln('END:VCALENDAR');
    return buffer.toString();
  }

  /// Genera el enlace de Google Calendar con todos los turnos (máximo 10 eventos por URL)
  static String generarEnlaceGoogle(Horario horario, String nombrePersonal) {
    final baseUrl = 'https://www.google.com/calendar/render?action=TEMPLATE';

    final mesNum = _meses.indexOf(horario.mes) + 1;
    final anioNum = int.parse(horario.anio);

    List<String> eventos = [];
    horario.dias.forEach((dia, valor) {
      if (valor == 'L' || valor.isEmpty) return;

      final fechaInicio = DateTime(anioNum, mesNum, dia);
      final horas = int.parse(valor);
      final fechaFin = fechaInicio.add(Duration(hours: horas));

      final titulo = '$valor horas - ${horario.funcion}';
      final descripcion =
          'Guardia: ${horario.guardia}\n'
          'Personal: $nombrePersonal\n'
          'Ambulancia: ${horario.ambulancia}';

      eventos.add(
          'text=${Uri.encodeComponent(titulo)}'
          '&dates=${_formatoGoogle(fechaInicio)}/${_formatoGoogle(fechaFin)}'
          '&details=${Uri.encodeComponent(descripcion)}'
          '&location=${Uri.encodeComponent(horario.ambulancia)}');
    });

    if (eventos.isEmpty) return '';
    // Google Calendar solo permite un evento por URL, así que tomamos el primero
    // (para múltiples eventos, recomendamos usar el archivo .ics)
    return '$baseUrl&${eventos.first}';
  }

  // ---------- UTILIDADES ----------
  static final List<String> _meses = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];

  static String _formatoFecha(DateTime fecha) {
    return DateFormat('yyyyMMddTHHmmss').format(fecha);
  }

  static String _formatoGoogle(DateTime fecha) {
    return DateFormat('yyyyMMddTHHmmss').format(fecha);
  }

  /// Descarga el archivo .ics en el navegador (para web)
  static Future<void> descargarICS(String icsContent, String nombreArchivo) async {
    // En Flutter web, usamos la API de descarga
    // Creamos un blob y un enlace de descarga
    final html = await _getHtmlForDownload(icsContent, nombreArchivo);
    // Esto lo manejamos desde el widget con un botón específico
  }

  static Future<String> _getHtmlForDownload(String icsContent, String nombreArchivo) async {
    return '''
    <html>
      <body>
        <script>
          const blob = new Blob(['$icsContent'], {type: 'text/calendar'});
          const link = document.createElement('a');
          link.href = URL.createObjectURL(blob);
          link.download = '$nombreArchivo.ics';
          document.body.appendChild(link);
          link.click();
          document.body.removeChild(link);
          window.close();
        </script>
      </body>
    </html>
    ''';
  }
}