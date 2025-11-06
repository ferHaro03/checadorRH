import 'package:flutter/material.dart';
import 'package:u3_p2_checador/view_horarios.dart';
import 'package:u3_p2_checador/view_inicio.dart';
import 'package:u3_p2_checador/view_materias.dart';
import 'package:u3_p2_checador/view_profesores.dart';
import 'package:u3_p2_checador/view_reportes.dart';
import 'package:u3_p2_checador/form_horario.dart';
import 'package:u3_p2_checador/form_materia.dart';
import 'package:u3_p2_checador/form_profesor.dart';

class home extends StatefulWidget {
  const home({super.key});

  @override
  State<home> createState() => _homeState();
}

class _homeState extends State<home> {
  int _selectedIndex = 0;

  static const List<String> _widgetTitles = <String>[
    'Registrar Asistencia',
    'Profesores',
    'Materias',
    'Horarios',
    'Reporte de Asistencias',
  ];

  final GlobalKey<viewInicioState> _inicioKey = GlobalKey<viewInicioState>();
  final GlobalKey<ViewProfesoresState> _profesoresKey = GlobalKey<ViewProfesoresState>();
  final GlobalKey<ViewMateriasState> _materiasKey = GlobalKey<ViewMateriasState>();
  final GlobalKey<ViewHorariosState> _horariosKey = GlobalKey<ViewHorariosState>();
  final GlobalKey<ViewReportesState> _reportesKey = GlobalKey<ViewReportesState>();

  late final List<Widget> _views;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_widgetTitles[_selectedIndex]),
        actions: [
          if (_buildAddButton() != null) _buildAddButton()!,
        ],
      ),
      body: IndexedStack(
        index: _selectedIndex,
        children: _views,
      ),
      bottomNavigationBar: BottomNavigationBar(
        items: const <BottomNavigationBarItem>[
          BottomNavigationBarItem(
            icon: Icon(Icons.checklist_rtl),
            label: 'Inicio',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.school_outlined),
            label: 'Profesores',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.book_outlined),
            label: 'Materias',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.schedule_outlined),
            label: 'Horarios',
          ),
          BottomNavigationBarItem(
            icon: Icon(Icons.bar_chart_outlined),
            label: 'Reportes',
          ),
        ],
        currentIndex: _selectedIndex,
        onTap: _onItemTapped,
      ),
    );
  }

  void initState() {
    super.initState();
    _views = [
      viewInicio(key: _inicioKey),
      ViewProfesores(key: _profesoresKey),
      ViewMaterias(key: _materiasKey),
      ViewHorarios(key: _horariosKey),
      ViewReportes(key: _reportesKey),
    ];
  }

  void _onItemTapped(int index) {
    setState(() {
      _selectedIndex = index;
    });
  }

  // Navega al formulario de "Agregar" correspondiente
  void _navigateToAdd() {
    Widget? targetView;

    switch (_selectedIndex) {
      case 1: // Profesores
        targetView = formProfesor(
          // Llama a refresh() en la vista de profesores cuando el form se cierra
          onDataChanged: () => _profesoresKey.currentState?.refresh(),
        );
        break;
      case 2: // Materias
        targetView = formMateria(
          onDataChanged: () => _materiasKey.currentState?.refresh(),
        );
        break;
      case 3: // Horarios
        targetView = formHorario(
          onDataChanged: () {
            _horariosKey.currentState?.refresh();
            _inicioKey.currentState?.refresh(); // Refresca inicio también
          },
        );
        break;
    }

    if (targetView != null) {
      Navigator.push(
        context,
        MaterialPageRoute(builder: (context) => targetView!),
      );
    }
  }

  Widget? _buildAddButton() {
    if (_selectedIndex == 1 || _selectedIndex == 2 || _selectedIndex == 3) {
      return IconButton(
        icon: const Icon(Icons.add_circle_outline, size: 28),
        tooltip: 'Agregar Nuevo',
        onPressed: _navigateToAdd,
      );
    }
    return null; // No muestra el botón si no es necesario
  }

}
