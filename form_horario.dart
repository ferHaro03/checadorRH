import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/horario.dart';
import 'package:u3_p2_checador/profesor.dart';
import 'package:u3_p2_checador/materia.dart';

class formHorario extends StatefulWidget {
  final VoidCallback? onDataChanged;
  final Horario? horario;

  const formHorario({
    super.key,
    this.onDataChanged,
    this.horario,
  });

  @override
  State<formHorario> createState() => _formHorarioState();
}

class _formHorarioState extends State<formHorario> {
  final _formKey = GlobalKey<FormState>();
  final _horaController = TextEditingController();
  final _edificioController = TextEditingController();
  final _salonController = TextEditingController();

  late Future<List<Profesor>> _profesores;
  late Future<List<Materia>> _materias;

  Profesor? _profesorSeleccionado;
  Materia? _materiaSeleccionada;
  TimeOfDay? _horaSeleccionada;

  bool _isSaving = false;
  bool _esModoEdicion = false;
  bool _dropdownsInicializados = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esModoEdicion ? 'Editar Horario' : 'Nuevo Horario'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              FutureBuilder<List<Profesor>>(
                future: _profesores,
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const CircularProgressIndicator();
                  if (_esModoEdicion &&
                      !_dropdownsInicializados &&
                      snapshot.hasData) {
                    try {
                      _profesorSeleccionado = snapshot.data!.firstWhere(
                              (p) => p.nprofesor == widget.horario!.nprofesor);
                    } catch (e) {}
                  }

                  return DropdownButtonFormField<Profesor>(
                    value: _profesorSeleccionado,
                    decoration: const InputDecoration(
                        labelText: 'Profesor', border: OutlineInputBorder()),
                    items: snapshot.data!
                        .map((p) => DropdownMenuItem(
                      value: p,
                      child: Text(p.nombre),
                    ))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _profesorSeleccionado = val),
                    validator: (val) =>
                    val == null ? 'Seleccione un profesor' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              // Dropdown Materias
              FutureBuilder<List<Materia>>(
                future: _materias,
                builder: (context, snapshot) {
                  if (!snapshot.hasData)
                    return const CircularProgressIndicator();

                  if (_esModoEdicion &&
                      !_dropdownsInicializados &&
                      snapshot.hasData) {
                    try {
                      _materiaSeleccionada = snapshot.data!.firstWhere(
                              (m) => m.nmat == widget.horario!.nmat);
                      _dropdownsInicializados = true; // Marcar como inicializado
                    } catch (e) {}
                  }

                  return DropdownButtonFormField<Materia>(
                    value: _materiaSeleccionada,
                    decoration: const InputDecoration(
                        labelText: 'Materia', border: OutlineInputBorder()),
                    items: snapshot.data!
                        .map((m) => DropdownMenuItem(
                      value: m,
                      child: Text(m.descripcion),
                    ))
                        .toList(),
                    onChanged: (val) =>
                        setState(() => _materiaSeleccionada = val),
                    validator: (val) =>
                    val == null ? 'Seleccione una materia' : null,
                  );
                },
              ),
              const SizedBox(height: 16),
              // Selector de Hora
              TextFormField(
                controller: _horaController,
                decoration: const InputDecoration(
                    labelText: 'Hora',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.access_time)),
                readOnly: true,
                onTap: _selectHora,
                validator: (val) =>
                (val == null || val.isEmpty) ? 'Seleccione una hora' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _edificioController,
                decoration: const InputDecoration(
                    labelText: 'Edificio',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.business_outlined)),
                validator: (val) =>
                (val == null || val.isEmpty) ? 'Ingrese un edificio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _salonController,
                decoration: const InputDecoration(
                    labelText: 'Salón',
                    border: OutlineInputBorder(),
                    prefixIcon: Icon(Icons.class_outlined)),
                validator: (val) =>
                (val == null || val.isEmpty) ? 'Ingrese un salón' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveHorario,
                style: ElevatedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                ),
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_esModoEdicion ? 'Actualizar Horario' : 'Guardar Horario',
                    style: const TextStyle(fontSize: 16)),
              ),
            ],
          ),
        ),
      ),
    );
  }

  void initState() {
    super.initState();
    _profesores = DBAsistenciaService.instance.getAllProfesores();
    _materias = DBAsistenciaService.instance.getAllMaterias();

    if (widget.horario != null) {
      _esModoEdicion = true;
      final h = widget.horario!;
      _edificioController.text = h.edificio;
      _salonController.text = h.salon;
      _horaController.text = h.hora;

      try {
        final parts = h.hora.split(':');
        _horaSeleccionada =
            TimeOfDay(hour: int.parse(parts[0]), minute: int.parse(parts[1]));
      } catch (e) {}
    }
  }

  Future<void> _selectHora() async {
    final TimeOfDay? picked = await showTimePicker(
      context: context,
      initialTime: _horaSeleccionada ?? TimeOfDay.now(),
    );
    if (picked != null && picked != _horaSeleccionada) {
      setState(() {
        _horaSeleccionada = picked;
        _horaController.text = picked.format(context);
      });
    }
  }

  Future<void> _saveHorario() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;
    if (_profesorSeleccionado == null ||
        _materiaSeleccionada == null ||
        _horaSeleccionada == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
            content: Text('Por favor, complete todos los campos.'),
            backgroundColor: Colors.orange),
      );
      return;
    }

    setState(() { _isSaving = true; });

    final horarioAGuardar = Horario(
      nhorario: _esModoEdicion ? widget.horario!.nhorario : null,
      nprofesor: _profesorSeleccionado!.nprofesor,
      nmat: _materiaSeleccionada!.nmat,
      hora:
      '${_horaSeleccionada!.hour.toString().padLeft(2, '0')}:${_horaSeleccionada!.minute.toString().padLeft(2, '0')}',
      edificio: _edificioController.text,
      salon: _salonController.text,
    );

    try {
      if (_esModoEdicion) {
        await DBAsistenciaService.instance.updateHorario(horarioAGuardar);
      } else {
        await DBAsistenciaService.instance.createHorario(horarioAGuardar);
      }
      widget.onDataChanged?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text(_esModoEdicion ? 'Horario actualizado.' : 'Horario guardado.'),
              backgroundColor: Colors.green),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() { _isSaving = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
            content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
      );
    }
  }

}
