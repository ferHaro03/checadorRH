import 'package:flutter/material.dart';
import 'package:u3_p2_checador/database.dart';
import 'package:u3_p2_checador/materia.dart';

class formMateria extends StatefulWidget {
  final VoidCallback? onDataChanged;
  final Materia? materia;

  const formMateria({
    super.key,
    this.onDataChanged,
    this.materia,
  });

  @override
  State<formMateria> createState() => _formMateriaState();
}

class _formMateriaState extends State<formMateria> {
  final _formKey = GlobalKey<FormState>();
  final _idController = TextEditingController();
  final _descripcionController = TextEditingController();

  bool _isSaving = false;
  bool _esModoEdicion = false;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text(_esModoEdicion ? 'Editar Materia' : 'Nueva Materia'),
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
                  labelText: 'ID Materia (NMat)',
                  prefixIcon: Icon(Icons.pin_outlined),
                  filled: _esModoEdicion,
                  fillColor: _esModoEdicion ? Colors.grey[200] : null,
                ),
                validator: (val) => (val == null || val.isEmpty) ? 'El ID es obligatorio' : null,
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _descripcionController,
                decoration: const InputDecoration(
                  labelText: 'Descripción',
                  prefixIcon: Icon(Icons.description_outlined),
                ),
                validator: (val) => (val == null || val.isEmpty) ? 'La descripción es obligatoria' : null,
              ),
              const SizedBox(height: 32),
              ElevatedButton(
                onPressed: _isSaving ? null : _saveMateria,
                child: _isSaving
                    ? const CircularProgressIndicator(color: Colors.white)
                    : Text(_esModoEdicion ? 'Actualizar' : 'Guardar Materia',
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
    if (widget.materia != null) {
      _esModoEdicion = true;
      final m = widget.materia!;
      _idController.text = m.nmat;
      _descripcionController.text = m.descripcion;
    }
  }

  Future<void> _saveMateria() async {
    if (!(_formKey.currentState?.validate() ?? false)) return;

    setState(() { _isSaving = true; });

    final materiaAGuardar = Materia(
      nmat: _idController.text,
      descripcion: _descripcionController.text,
    );

    try {
      if (_esModoEdicion) {
        await DBAsistenciaService.instance.updateMateria(materiaAGuardar);
      } else {
        await DBAsistenciaService.instance.createMateria(materiaAGuardar);
      }

      widget.onDataChanged?.call();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(_esModoEdicion ? 'Materia actualizada.' : 'Materia guardada.'),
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
    _descripcionController.dispose();
    super.dispose();
  }

}
