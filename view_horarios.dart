import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/horario.dart';
import 'package:u3_p2_checador/form_horario.dart';

class ViewHorarios extends StatefulWidget {
  const ViewHorarios({super.key});

  @override
  State<ViewHorarios> createState() => ViewHorariosState();
}

class ViewHorariosState extends State<ViewHorarios> {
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
                leading: const Icon(Icons.schedule_outlined),
                title: Text(horario.descMateria ?? 'N/A',
                    style: const TextStyle(fontWeight: FontWeight.bold)),
                subtitle: Text(
                    '${horario.nombreProfesor ?? 'N/A'}\n${horario.hora} - Edif: ${horario.edificio}, Salón: ${horario.salon}'),
                isThreeLine: true,
                trailing: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    IconButton(
                      icon: Icon(Icons.edit_outlined, color: Colors.blue[700]),
                      onPressed: () => _navigateToEdit(horario),
                    ),
                    IconButton(
                      icon: const Icon(Icons.delete_outline,
                          color: Colors.redAccent),
                      onPressed: () => _showDeleteConfirmation(horario),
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

  void initState() {
    super.initState();
    refresh();
  }

  void refresh() {
    setState(() {
      _horarios = DBAsistenciaService.instance.getAllHorarios();
    });
  }

  void _navigateToEdit(Horario horario) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => formHorario(
          horario: horario,
          onDataChanged: refresh,
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Horario horario) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
            '¿Eliminar el horario de ${horario.nombreProfesor} para ${horario.descMateria}?\n\nTodas sus asistencias asociadas serán eliminadas.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              if (horario.nhorario != null) {
                await DBAsistenciaService.instance.deleteHorario(horario.nhorario!);
                Navigator.pop(context);
                refresh();
              }
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

}
