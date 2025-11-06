import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/profesor.dart';

class formProfesor extends StatefulWidget {
  final VoidCallback? onDataChanged;
  final Profesor? profesor;

  const formProfesor({
    super.key,
    this.onDataChanged,
    this.profesor,
  });

  @override
  State<formProfesor> createState() => _formProfesorState();
}

class _formProfesorState extends State<formProfesor> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _nombreController = TextEditingController();
  final _carreraController = TextEditingController();

  bool _isSaving = false;
  bool _esModoEdicion = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esModoEdicion ? 'Editar Profesor' : 'Nuevo Profesor'),
      ),
      body: Padding(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: ListView(
            children: [
              TextFormField(
                controller: _idController,
                readOnly: _esModoEdicion,
                decoration: InputDecoration(
                  labelText: 'ID Profesor (NProfesor)',
                  prefixIcon: Icon(Icons.badge_outlined),
                  filled: _esModoEdicion, 
                  fillColor: _esModoEdicion ? Colors.grey[200] : null,
                ),
                validator: (val) => (val == null || val.isEmpty) ? 'El ID es obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _nombreController,
                decoration: const InputDecoration(
                  labelText: 'Nombre Completo',
                  prefixIcon: Icon(Icons.person_outline),
                ),
                validator: (val) => (val == null || val.isEmpty) ? 'El nombre es obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _carreraController,
                decoration: const InputDecoration(
                  labelText: 'Carrera',
                  prefixIcon: Icon(Icons.work_outline),
                ),
                validator: (val) => (val == null || val.isEmpty) ? 'La carrera es obligatoria' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveProfesor,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_esModoEdicion ? 'Actualizar' : 'Guardar Profesor',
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
    if (widget.profesor != null) {
      _esModoEdicion = true;
      final p = widget.profesor!;
      _idController.text = p.nprofesor;
      _nombreController.text = p.nombre;
      _carreraController.text = p.carrera;
    }
  }

  Future<void> _saveProfesor() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() { _isSaving = true; });

    final profesorAGuardar = Profesor(
      nprofesor: _idController.text,
      nombre: _nombreController.text,
      carrera: _carreraController.text,
    );

    try {
      if (_esModoEdicion) {
        await DBAsistenciaService.instance.updateProfesor(profesorAGuardar);
      } else {
        await DBAsistenciaService.instance.createProfesor(profesorAGuardar);
      }

      widget.onDataChanged?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_esModoEdicion ? 'Profesor actualizado.' : 'Profesor guardado.'),
            backgroundColor: Colors.green,
          ),
        );
        Navigator.pop(context);
      }
    } catch (e) {
      setState(() { _isSaving = false; });
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Error al guardar: $e'), backgroundColor: Colors.red),
      );
    }
  }

  void dispose() {
    _idController.dispose();
    _nombreController.dispose();
    _carreraController.dispose();
    super.dispose();
  }

}
