import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/asistencia.dart';
import 'package:u3_p2_checador/profesor.dart';

class ViewReportes extends StatefulWidget {
  const ViewReportes({super.key});

  @override
  State<ViewReportes> createState() => ViewReportesState();
}

class ViewReportesState extends State<ViewReportes> {
  late Future<List<Asistencia>> _asistencias;
  late Future<List<Profesor>> _profesores;

  Profesor? _profesorSeleccionado;
  List<bool> _tipoFiltro = [true, false, false];

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        _buildFiltroProfesor(),
        _buildFiltroTipo(),
        const Divider(height: 1),
        Expanded(
          child: FutureBuilder<List<Asistencia>>(
            future: _asistencias,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('No hay asistencias registradas.',
                      style: TextStyle(fontSize: 18)),
                );
              }

              final asistencias = snapshot.data!;
              return ListView.builder(
                itemCount: asistencias.length,
                itemBuilder: (context, index) {
                  final asistencia = asistencias[index];
                  final bool esPresente = asistencia.asistencia;
                  return Card(
                    child: ListTile(
                      leading: Icon(
                        esPresente ? Icons.check_circle_outline : Icons.cancel_outlined,
                        color: esPresente ? Colors.green[700] : Colors.red[700],
                      ),
                      title: Text(asistencia.nombreProfesor ?? 'N/A',
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          '${asistencia.descMateria ?? 'N/A'}\n${asistencia.fecha} - ${asistencia.hora}'),
                      isThreeLine: true,
                    ),
                  );
                },
              );
            },
          ),
        ),
      ],
    );
  }

  void initState() {
    super.initState();
    _profesores = DBAsistenciaService.instance.getAllProfesores();
    refresh();
  }

  void refresh() {
    setState(() {
      _asistencias = _fetchAsistenciasFiltradas();
    });
  }

  Future<List<Asistencia>> _fetchAsistenciasFiltradas() async {
    List<Asistencia> todasLasAsistencias;

    if (_profesorSeleccionado == null) {
      // Trae todas las asistencias de todos
      todasLasAsistencias = await DBAsistenciaService.instance.getAllAsistencias();
    } else {
      // Trae todas las asistencias de un profesor específico
      if (_tipoFiltro[2]) { // Faltas
        return DBAsistenciaService.instance.getFaltasPorProfesor(_profesorSeleccionado!.nprofesor);
      }
      todasLasAsistencias = await DBAsistenciaService.instance.getAllAsistencias();
      todasLasAsistencias = todasLasAsistencias.where((a) => a.nombreProfesor == _profesorSeleccionado!.nombre).toList();
    }
    if (_tipoFiltro[1]) { // Presentes
      return todasLasAsistencias.where((a) => a.asistencia == true).toList();
    } else if (_tipoFiltro[2]) { // Faltas
      return todasLasAsistencias.where((a) => a.asistencia == false).toList();
    }

    return todasLasAsistencias; // Todos
  }

  // Widget para el Dropdown de profesores
  Widget _buildFiltroProfesor() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 12, 16, 8),
      child: FutureBuilder<List<Profesor>>(
        future: _profesores,
        builder: (context, snapshot) {
          if (!snapshot.hasData) return const SizedBox.shrink();

          return DropdownButtonFormField<Profesor>(
            value: _profesorSeleccionado,
            decoration: InputDecoration(
              labelText: 'Filtrar por profesor',
              border: OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
              contentPadding: const EdgeInsets.symmetric(vertical: 10, horizontal: 12),
              // Botón para limpiar el filtro
              suffixIcon: _profesorSeleccionado != null
                  ? IconButton(
                icon: Icon(Icons.clear, size: 20),
                onPressed: () {
                  setState(() {
                    _profesorSeleccionado = null;
                    refresh();
                  });
                },
              )
                  : null,
            ),
            items: snapshot.data!.map((profesor) {
              return DropdownMenuItem<Profesor>(
                value: profesor,
                child: Text(profesor.nombre),
              );
            }).toList(),
            onChanged: (Profesor? val) {
              setState(() {
                _profesorSeleccionado = val;
                refresh();
              });
            },
          );
        },
      ),
    );
  }

  // Widget para los botones de filtro (Todos, Presentes, Faltas)
  Widget _buildFiltroTipo() {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: ToggleButtons(
        isSelected: _tipoFiltro,
        borderRadius: BorderRadius.circular(12),
        onPressed: (int index) {
          setState(() {
            for (int i = 0; i < _tipoFiltro.length; i++) {
              _tipoFiltro[i] = i == index;
            }
            refresh(); // Actualiza la lista al cambiar el filtro
          });
        },
        children: const [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Todos'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Presentes'),
          ),
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.0),
            child: Text('Faltas'),
          ),
        ],
      ),
    );
  }

}
