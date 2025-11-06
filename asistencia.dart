class Asistencia {
  final int? idasistencia;
  final int nhorario;
  final String fecha;
  final bool asistencia;

  final String? nombreProfesor;
  final String? descMateria;
  final String? hora;

  Asistencia({
    this.idasistencia,
    required this.nhorario,
    required this.fecha,
    required this.asistencia,
    this.nombreProfesor,
    this.descMateria,
    this.hora,
  });

  Map<String, dynamic> toMap() {
    return {
      'idasistencia': idasistencia,
      'nhorario': nhorario,
      'fecha': fecha,
      'asistencia': asistencia ? 1 : 0,
    };
  }

  factory Asistencia.fromMap(Map<String, dynamic> map) {
    return Asistencia(
      idasistencia: map['idasistencia'],
      nhorario: map['nhorario'],
      fecha: map['fecha'],
      asistencia: map['asistencia'] == 1,
      nombreProfesor: map['nombre_profesor'],
      descMateria: map['desc_materia'],
      hora: map['hora'],
    );
  }
}