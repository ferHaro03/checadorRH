import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/profesor.dart';
import 'package:u3_p2_checador/form_profesor.dart';

class ViewProfesores extends StatefulWidget {
  const ViewProfesores({super.key});

  @override
  State<ViewProfesores> createState() => ViewProfesoresState();
}

class ViewProfesoresState extends State<ViewProfesores> {
  final _searchController = TextEditingController();
  late Future<List<Profesor>> _profesores;
  String _searchQuery = '';

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        Padding(
          padding: const EdgeInsets.all(10.0),
          child: TextField(
            controller: _searchController,
            decoration: InputDecoration(
              labelText: 'Buscar por nombre',
              prefixIcon: const Icon(Icons.search),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
              ),
              suffixIcon: _searchQuery.isNotEmpty
                  ? IconButton(
                icon: const Icon(Icons.clear),
                onPressed: () {
                  _searchController.clear();
                  _onSearchChanged('');
                },
              )
                  : null,
            ),
            onChanged: _onSearchChanged,
          ),
        ),
        Expanded(
          child: FutureBuilder<List<Profesor>>(
            future: _profesores,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('No hay profesores registrados.',
                      style: TextStyle(fontSize: 18)),
                );
              }

              final profesores = snapshot.data!;
              return ListView.builder(
                itemCount: profesores.length,
                itemBuilder: (context, index) {
                  final profesor = profesores[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.school),
                      title: Text(profesor.nombre,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text(
                          'ID: ${profesor.nprofesor}\nCarrera: ${profesor.carrera}'),
                      isThreeLine: true,
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit_outlined,
                                color: Colors.blue[700]),
                            onPressed: () => _navigateToEdit(profesor),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            onPressed: () => _showDeleteConfirmation(profesor),
                          ),
                        ],
                      ),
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
    refresh();
  }

  void refresh() {
    setState(() {
      if (_searchQuery.isEmpty) {
        _profesores = DBAsistenciaService.instance.getAllProfesores();
      } else {
        _profesores =
            DBAsistenciaService.instance.searchProfesoresPorNombre(_searchQuery);
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      refresh();
    });
  }

  void _navigateToEdit(Profesor profesor) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => formProfesor(
          profesor: profesor,
          onDataChanged: refresh,
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Profesor profesor) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
            '¿Eliminar a ${profesor.nombre}?\n\nTodas sus asistencias y horarios asociados serán eliminados.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              await DBAsistenciaService.instance.deleteProfesor(profesor.nprofesor);
              Navigator.pop(context);
              refresh();
            },
            child: const Text('Eliminar', style: TextStyle(color: Colors.red)),
          ),
        ],
      ),
    );
  }

  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

}
