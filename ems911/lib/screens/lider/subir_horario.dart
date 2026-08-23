import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:intl/intl.dart';
import '../../models/horario.dart';
import '../../services/horario_service.dart';

class SubirHorario extends StatefulWidget {
  const SubirHorario({super.key});

  @override
  State<SubirHorario> createState() => _SubirHorarioState();
}

class _SubirHorarioState extends State<SubirHorario> {
  final HorarioService _horarioService = HorarioService();
  final _formKey = GlobalKey<FormState>();
  bool _cargando = false;

  // ---------- SELECTORES PRINCIPALES ----------
  String? _mesSeleccionado;
  String? _anioSeleccionado;
  String? _ambulanciaSeleccionada;
  String? _funcionSeleccionada;
  String? _personalSeleccionado;
  String? _guardiaSeleccionada;
  int _totalHorasCalculado = 0;

  // ---------- LISTAS DE OPCIONES ----------
  final List<String> _meses = [
    'Enero', 'Febrero', 'Marzo', 'Abril', 'Mayo', 'Junio',
    'Julio', 'Agosto', 'Septiembre', 'Octubre', 'Noviembre', 'Diciembre'
  ];
  final List<String> _anios = ['2025', '2026', '2027', '2028'];
  final List<String> _ambulancias = ['IESS IVECO QUININDÉ'];
  final List<String> _funciones = ['PARAMÉDICO', 'OPERADOR'];
  final List<String> _guardias = ['GUARDIA 1', 'GUARDIA 2', 'GUARDIA 3', 'GUARDIA 4', 'GUARDIA 5'];
  List<String> _paramedicos = ['Cargando...'];

  // ---------- MAPA DE DÍAS ----------
  Map<int, String> _dias = {};
  int _diasDelMes = 30;

  @override
  void initState() {
    super.initState();
    _cargarParamedicos();
    // Inicializar con 31 días (luego se ajusta según mes/año)
    for (int i = 1; i <= 31; i++) {
      _dias[i] = 'L';
    }
  }

  // ---------- CARGAR PARAMÉDICOS DESDE FIRESTORE ----------
  Future<void> _cargarParamedicos() async {
    try {
      final user = FirebaseAuth.instance.currentUser;
      if (user == null) return;

      final querySnapshot = await FirebaseFirestore.instance
          .collection('usuarios')
          .where('rol', isEqualTo: 'paramedico')
          .get();

      List<String> nombres = querySnapshot.docs
          .map((doc) => doc['nombre'] ?? 'Sin nombre')
          .where((nombre) => nombre is String && nombre.isNotEmpty)
          .cast<String>()
          .toList();

      setState(() {
        _paramedicos = nombres.isNotEmpty ? nombres : ['No hay paramédicos'];
        _personalSeleccionado = _paramedicos.isNotEmpty ? _paramedicos.first : null;
      });
    } catch (e) {
      print('Error cargando paramédicos: $e');
      setState(() {
        _paramedicos = ['Error cargando'];
      });
    }
  }

  // ---------- ACTUALIZAR DÍAS SEGÚN MES/AÑO ----------
  void _actualizarDias() {
    if (_mesSeleccionado == null || _anioSeleccionado == null) return;

    final mesNum = _meses.indexOf(_mesSeleccionado!) + 1;
    final anioNum = int.parse(_anioSeleccionado!);
    // Calcular último día del mes
    final ultimoDia = DateFormat('d').format(
      DateTime(anioNum, mesNum + 1, 0),
    );
    _diasDelMes = int.parse(ultimoDia);

    // Asegurar que todos los días tengan valor
    for (int i = 1; i <= _diasDelMes; i++) {
      if (!_dias.containsKey(i)) {
        _dias[i] = 'L';
      }
    }
    // Eliminar días que ya no corresponden
    _dias.removeWhere((key, value) => key > _diasDelMes);

    _calcularTotalHoras();
  }

  // ---------- CALCULAR TOTAL DE HORAS ----------
  void _calcularTotalHoras() {
    int total = 0;
    for (int i = 1; i <= _diasDelMes; i++) {
      final valor = _dias[i] ?? 'L';
      if (valor == 'L') continue;
      final num = int.tryParse(valor);
      if (num != null) {
        total += num;
      }
    }
    setState(() {
      _totalHorasCalculado = total;
    });
  }

  // ---------- VALIDAR Y SUBIR ----------
  Future<void> _subirHorario() async {
    if (!_formKey.currentState!.validate()) return;

    // Validar que todos los días tengan valor
    for (int i = 1; i <= _diasDelMes; i++) {
      if (_dias[i] == null || _dias[i]!.isEmpty) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('❌ Todos los días deben tener un valor asignado'),
            backgroundColor: Colors.red,
          ),
        );
        return;
      }
    }

    // Validar que el total sea 160
    if (_totalHorasCalculado != 160) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('❌ El total de horas debe ser 160. Actual: $_totalHorasCalculado'),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() => _cargando = true);

    try {
      final horario = Horario(
        mes: _mesSeleccionado!,
        anio: _anioSeleccionado!,
        ambulancia: _ambulanciaSeleccionada!,
        funcion: _funcionSeleccionada!,
        nombre: _personalSeleccionado!,
        guardia: _guardiaSeleccionada!,
        dias: Map.from(_dias), // Copia del mapa
        totalHoras: _totalHorasCalculado,
        fechaSubida: DateTime.now(),
      );

      await _horarioService.subirHorario(horario);

      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('✅ Horario subido correctamente'),
          backgroundColor: Colors.green,
        ),
      );
      Navigator.pop(context, true);
    } catch (e) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('❌ Error: $e'), backgroundColor: Colors.red),
      );
    }

    setState(() => _cargando = false);
  }

  // ---------- EXPORTAR A GOOGLE CALENDAR ----------
  void _exportarCalendario() {
    if (_mesSeleccionado == null || _anioSeleccionado == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Selecciona mes y año primero'),
          backgroundColor: Colors.orange,
        ),
      );
      return;
    }

    final mesNum = _meses.indexOf(_mesSeleccionado!) + 1;
    final anioNum = int.parse(_anioSeleccionado!);
    final baseUrl = 'https://www.google.com/calendar/render?action=TEMPLATE';

    List<String> eventos = [];
    for (int i = 1; i <= _diasDelMes; i++) {
      final valor = _dias[i] ?? 'L';
      if (valor == 'L') continue;

      final fechaInicio = DateTime(anioNum, mesNum, i);
      final fechaFin = fechaInicio.add(Duration(hours: int.parse(valor)));
      final inicioStr = DateFormat('yyyyMMddTHHmmss').format(fechaInicio);
      final finStr = DateFormat('yyyyMMddTHHmmss').format(fechaFin);

      final titulo = '$valor horas - ${_funcionSeleccionada ?? "Turno"}';
      final desc = 'Guardia: ${_guardiaSeleccionada ?? ""}\nPersonal: $_personalSeleccionado';

      eventos.add('text=$titulo&dates=$inicioStr/$finStr&details=$desc');
    }

    if (eventos.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('No hay turnos para exportar'), backgroundColor: Colors.orange),
      );
      return;
    }

    final firstEvent = eventos.first;
    final fullUrl = '$baseUrl&$firstEvent';

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Exportar a Google Calendar'),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Text('Copia este enlace y pégalo en tu navegador:'),
            const SizedBox(height: 8),
            SelectableText(fullUrl, style: const TextStyle(fontSize: 12)),
            const SizedBox(height: 16),
            const Text('📌 Recomendación: Usa la extensión "Add to Calendar" para mejor integración.'),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cerrar'),
          ),
        ],
      ),
    );
  }

  // ---------- BUILD ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Subir Horario Mensual'),
        backgroundColor: const Color(0xFF003366),
        foregroundColor: Colors.white,
        actions: [
          IconButton(
            icon: const Icon(Icons.calendar_month),
            onPressed: _exportarCalendario,
            tooltip: 'Exportar a Google Calendar',
          ),
        ],
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // ---------- SELECCIONES PRINCIPALES ----------
                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Mes *'),
                  value: _mesSeleccionado,
                  items: _meses.map((mes) {
                    return DropdownMenuItem(value: mes, child: Text(mes));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _mesSeleccionado = value;
                      _actualizarDias();
                    });
                  },
                  validator: (value) => value == null ? 'Selecciona un mes' : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Año *'),
                  value: _anioSeleccionado,
                  items: _anios.map((anio) {
                    return DropdownMenuItem(value: anio, child: Text(anio));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _anioSeleccionado = value;
                      _actualizarDias();
                    });
                  },
                  validator: (value) => value == null ? 'Selecciona un año' : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Ambulancia *'),
                  value: _ambulanciaSeleccionada,
                  items: _ambulancias.map((amb) {
                    return DropdownMenuItem(value: amb, child: Text(amb));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _ambulanciaSeleccionada = value;
                    });
                  },
                  validator: (value) => value == null ? 'Selecciona una ambulancia' : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Función *'),
                  value: _funcionSeleccionada,
                  items: _funciones.map((func) {
                    return DropdownMenuItem(value: func, child: Text(func));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _funcionSeleccionada = value;
                    });
                  },
                  validator: (value) => value == null ? 'Selecciona una función' : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Personal *'),
                  value: _personalSeleccionado,
                  items: _paramedicos.map((nombre) {
                    return DropdownMenuItem(value: nombre, child: Text(nombre));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _personalSeleccionado = value;
                    });
                  },
                  validator: (value) => value == null || value == 'No hay paramédicos' ? 'Selecciona un paramédico' : null,
                ),
                const SizedBox(height: 12),

                DropdownButtonFormField<String>(
                  decoration: const InputDecoration(labelText: 'Guardia *'),
                  value: _guardiaSeleccionada,
                  items: _guardias.map((guardia) {
                    return DropdownMenuItem(value: guardia, child: Text(guardia));
                  }).toList(),
                  onChanged: (value) {
                    setState(() {
                      _guardiaSeleccionada = value;
                    });
                  },
                  validator: (value) => value == null ? 'Selecciona una guardia' : null,
                ),
                const SizedBox(height: 16),

                // ---------- DÍAS DEL MES ----------
                if (_mesSeleccionado != null && _anioSeleccionado != null) ...[
                  const Text(
                    'Días del mes (selecciona el tipo de turno para cada día)',
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  const SizedBox(height: 8),
                  Wrap(
                    spacing: 4,
                    runSpacing: 4,
                    children: List.generate(_diasDelMes, (index) {
                      int dia = index + 1;
                      return SizedBox(
                        width: 60,
                        child: DropdownButtonFormField<String>(
                          value: _dias[dia] ?? 'L',
                          items: const [
                            DropdownMenuItem(value: 'L', child: Text('L')),
                            DropdownMenuItem(value: '8', child: Text('8')),
                            DropdownMenuItem(value: '12', child: Text('12')),
                            DropdownMenuItem(value: '16', child: Text('16')),
                            DropdownMenuItem(value: '24', child: Text('24')),
                          ],
                          onChanged: (value) {
                            setState(() {
                              _dias[dia] = value!;
                              _calcularTotalHoras();
                            });
                          },
                          decoration: InputDecoration(
                            labelText: dia.toString(),
                            border: const OutlineInputBorder(),
                            isDense: true,
                            contentPadding: const EdgeInsets.symmetric(vertical: 2, horizontal: 4),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
                const SizedBox(height: 20),

                // ---------- TOTAL DE HORAS ----------
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: _totalHorasCalculado == 160 ? Colors.green.shade50 : Colors.red.shade50,
                    borderRadius: BorderRadius.circular(8),
                    border: Border.all(
                      color: _totalHorasCalculado == 160 ? Colors.green : Colors.red,
                    ),
                  ),
                  child: Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Total de horas calculado:',
                        style: TextStyle(fontWeight: FontWeight.bold),
                      ),
                      Text(
                        '$_totalHorasCalculado h',
                        style: TextStyle(
                          fontSize: 20,
                          fontWeight: FontWeight.bold,
                          color: _totalHorasCalculado == 160 ? Colors.green : Colors.red,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 30),

                // ---------- BOTÓN DE SUBIDA ----------
                SizedBox(
                  width: double.infinity,
                  height: 50,
                  child: ElevatedButton(
                    onPressed: _cargando ? null : _subirHorario,
                    style: ElevatedButton.styleFrom(
                      backgroundColor: Colors.green,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: _cargando
                        ? const CircularProgressIndicator(color: Colors.white)
                        : const Text(
                            'SUBIR HORARIO',
                            style: TextStyle(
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
      ),
    );
  }
}