import 'package:flutter/material.dart';
import 'package:intl/intl.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/horario.dart';
import 'package:u3_p2_checador/asistencia.dart';

class viewInicio extends StatefulWidget {
  const viewInicio({super.key});

  @override
  State<viewInicio> createState() => viewInicioState();
}

class viewInicioState extends State<viewInicio> {
  late Future<List<Horario>> _horarios;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<List<Horario>>(
      future: _horarios,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        } else if (snapshot.hasError) {
          return Center(child: Text('Error: ${snapshot.error}'));
        } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
          return const Center(
            child: Text('No hay horarios registrados.',
                style: TextStyle(fontSize: 18)),
          );
        }

        final horarios = snapshot.data!;
        return ListView.builder(
          itemCount: horarios.length,
          itemBuilder: (context, index) {
            final horario = horarios[index];
            return Card(
              child: ListTile(
                leading: const Icon(Icons.schedule),
                title: Text(horario.nombreProfesor ?? 'N/A',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    '${horario.descMateria ?? 'N/A'}\n${horario.hora} - Edif: ${horario.edificio}, Salón: ${horario.salon}'),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.cancel_outlined, color: Colors.red[700]),
                      tooltip: 'Marcar Ausente',
                      onPressed: () => _confirmAsistencia(horario, false),
                    ),
                    IconButton(
                      icon: Icon(Icons.check_circle_outline,
                          color: Colors.green[700]),
                      tooltip: 'Marcar Presente',
                      onPressed: () => _confirmAsistencia(horario, true),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void initState(){
    super.initState();
    refresh();
  }

  void refresh() {
    setState(() {
      _horarios = DBAsistenciaService.instance.getAllHorarios();
    });
  }

  Future<void> _registrarAsistencia(Horario horario, bool estuvoPresente) async {
    final fechaHoy = DateFormat('yyyy-MM-dd').format(DateTime.now());

    final asistencia = Asistencia(
      nhorario: horario.nhorario!,
      fecha: fechaHoy,
      asistencia: estuvoPresente,
    );

    try {
      await DBAsistenciaService.instance.createAsistencia(asistencia);
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
              '${horario.nombreProfesor} - ${estuvoPresente ? 'Presente' : 'Ausente'}'),
          backgroundColor: estuvoPresente ? Colors.green : Colors.orange,
        ),
      );
    } catch (e) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error al registrar: $e'),
            backgroundColor: Colors.red),
      );
    }
  }

  void _confirmAsistencia(Horario horario, bool estuvoPresente) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
            'Confirmar ${estuvoPresente ? 'Asistencia' : 'Falta'}'),
        content: Text(
            '¿Desea marcar como ${estuvoPresente ? 'PRESENTA' : 'AUSENTE'} a ${horario.nombreProfesor} para la clase de ${horario.descMateria} de hoy?'),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Cancelar'),
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              _registrarAsistencia(horario, estuvoPresente);
            },
            child: Text('Confirmar',
                style: TextStyle(
                    color:
                    estuvoPresente ? Colors.green[700] : Colors.red[700])),
          ),
        ],
      ),
    );
  }

}
