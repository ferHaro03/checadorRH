class Horario {
  final int? nhorario;
  final String nprofesor;
  final String nmat;
  final String hora;
  final String edificio;
  final String salon;
  
  final String? nombreProfesor;
  final String? descMateria;

  Horario({
    this.nhorario,
    required this.nprofesor,
    required this.nmat,
    required this.hora,
    required this.edificio,
    required this.salon,
    this.nombreProfesor,
    this.descMateria,
  });

  Map<String, dynamic> toMap() {
    return {
      'nhorario': nhorario,
      'nprofesor': nprofesor,
      'nmat': nmat,
      'hora': hora,
      'edificio': edificio,
      'salon': salon,
    };
  }

  factory Horario.fromMap(Map<String, dynamic> map) {
    return Horario(
      nhorario: map['nhorario'],
      nprofesor: map['nprofesor'],
      nmat: map['nmat'],
      hora: map['hora'],
      edificio: map['edificio'],
      salon: map['salon'],
      nombreProfesor: map['nombre_profesor'],
      descMateria: map['desc_materia'],
    );
  }
}