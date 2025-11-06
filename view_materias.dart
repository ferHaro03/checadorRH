import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/materia.dart';
import 'package:u3_p2_checador/form_materia.dart';

class ViewMaterias extends StatefulWidget {
  const ViewMaterias({super.key});

  @override
  State<ViewMaterias> createState() => ViewMateriasState();
}

class ViewMateriasState extends State<ViewMaterias> {
  final _searchController = TextEditingController();
  late Future<List<Materia>> _materias;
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
              labelText: 'Buscar por descripción',
              prefixIcon: const Icon(Icons.search),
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
        // Lista de resultados
        Expanded(
          child: FutureBuilder<List<Materia>>(
            future: _materias,
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(child: CircularProgressIndicator());
              } else if (snapshot.hasError) {
                return Center(child: Text('Error: ${snapshot.error}'));
              } else if (!snapshot.hasData || snapshot.data!.isEmpty) {
                return const Center(
                  child: Text('No hay materias registradas.',
                      style: TextStyle(fontSize: 18)),
                );
              }

              final materias = snapshot.data!;
              return ListView.builder(
                itemCount: materias.length,
                itemBuilder: (context, index) {
                  final materia = materias[index];
                  return Card(
                    child: ListTile(
                      leading: const Icon(Icons.book_outlined),
                      title: Text(materia.descripcion,
                          style: const TextStyle(fontWeight: FontWeight.bold)),
                      subtitle: Text('ID: ${materia.nmat}'),
                      trailing: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          IconButton(
                            icon: Icon(Icons.edit_outlined,
                                color: Colors.blue[700]),
                            onPressed: () => _navigateToEdit(materia),
                          ),
                          IconButton(
                            icon: const Icon(Icons.delete_outline,
                                color: Colors.redAccent),
                            onPressed: () => _showDeleteConfirmation(materia),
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
        _materias = DBAsistenciaService.instance.getAllMaterias();
      } else {
        _materias =
            DBAsistenciaService.instance.searchMateriasPorDescripcion(_searchQuery);
      }
    });
  }

  void _onSearchChanged(String query) {
    setState(() {
      _searchQuery = query;
      refresh();
    });
  }

  void _navigateToEdit(Materia materia) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => formMateria(
          materia: materia,
          onDataChanged: refresh,
        ),
      ),
    );
  }

  void _showDeleteConfirmation(Materia materia) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Confirmar eliminación'),
        content: Text(
            '¿Eliminar ${materia.descripcion}?\n\nTodos sus horarios y asistencias asociadas serán eliminados.'),
        actions: [
          TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Cancelar')),
          TextButton(
            onPressed: () async {
              await DBAsistenciaService.instance.deleteMateria(materia.nmat);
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
