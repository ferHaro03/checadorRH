import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:u3_p2_checador/profesor.dart';
import 'package:u3_p2_checador/materia.dart';
import 'package:u3_p2_checador/horario.dart';
import 'package:u3_p2_checador/asistencia.dart';

class DBAsistenciaService {
  static final DBAsistenciaService instance = DBAsistenciaService._init();
  static Database? _database;
  DBAsistenciaService._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('asistencia_profesores.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 1,
      onConfigure: (db) {
        // Activar llaves foráneas
        return db.execute("PRAGMA foreign_keys = ON");
      },
      onCreate: _createDB,
    );
  }

  Future _createDB(Database db, int version) async {
    await db.execute('''
      CREATE TABLE PROFESOR(
        nprofesor TEXT PRIMARY KEY, 
        nombre TEXT NOT NULL, 
        carrera TEXT
      )
    ''');
    await db.execute('''
      CREATE TABLE MATERIA(
        nmat TEXT PRIMARY KEY, 
        descripcion TEXT NOT NULL
      )
    ''');
    await db.execute('''
      CREATE TABLE HORARIO(
        nhorario INTEGER PRIMARY KEY AUTOINCREMENT, 
        nprofesor TEXT NOT NULL,
        nmat TEXT NOT NULL, 
        hora TEXT NOT NULL, 
        edificio TEXT,
        salon TEXT,
        FOREIGN KEY (nprofesor) REFERENCES PROFESOR(nprofesor) 
          ON DELETE CASCADE ON UPDATE CASCADE,
        FOREIGN KEY (nmat) REFERENCES MATERIA(nmat) 
          ON DELETE CASCADE ON UPDATE CASCADE
      )
    ''');
    await db.execute('''
      CREATE TABLE ASISTENCIA(
        idasistencia INTEGER PRIMARY KEY AUTOINCREMENT, 
        nhorario INTEGER NOT NULL,
        fecha TEXT NOT NULL, 
        asistencia INTEGER NOT NULL, 
        FOREIGN KEY (nhorario) REFERENCES HORARIO(nhorario) 
          ON DELETE CASCADE ON UPDATE CASCADE
      )
    ''');
  }

  // --- CRUD PROFESOR ---

  Future<int> createProfesor(Profesor profesor) async {
    final db = await instance.database;
    return await db.insert(
      'PROFESOR',
      profesor.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateProfesor(Profesor profesor) async {
    final db = await instance.database;
    return await db.update(
      'PROFESOR',
      profesor.toMap(),
      where: 'nprofesor = ?',
      whereArgs: [profesor.nprofesor],
    );
  }

  Future<List<Profesor>> getAllProfesores() async {
    final db = await instance.database;
    final result = await db.query('PROFESOR', orderBy: 'nombre');
    return result.map((json) => Profesor.fromMap(json)).toList();
  }

  Future<int> deleteProfesor(String nprofesor) async {
    final db = await instance.database;
    return await db.delete('PROFESOR', where: 'nprofesor = ?', whereArgs: [nprofesor]);
  }

  // --- CRUD MATERIA ---

  Future<int> createMateria(Materia materia) async {
    final db = await instance.database;
    return await db.insert(
      'MATERIA',
      materia.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<int> updateMateria(Materia materia) async {
    final db = await instance.database;
    return await db.update(
      'MATERIA',
      materia.toMap(),
      where: 'nmat = ?',
      whereArgs: [materia.nmat],
    );
  }

  Future<List<Materia>> getAllMaterias() async {
    final db = await instance.database;
    final result = await db.query('MATERIA', orderBy: 'descripcion');
    return result.map((json) => Materia.fromMap(json)).toList();
  }

  Future<int> deleteMateria(String nmat) async {
    final db = await instance.database;
    return await db.delete('MATERIA', where: 'nmat = ?', whereArgs: [nmat]);
  }

  // --- CRUD HORARIO ---

  Future<int> createHorario(Horario horario) async {
    final db = await instance.database;
    return await db.insert('HORARIO', horario.toMap());
  }

  Future<int> updateHorario(Horario horario) async {
    final db = await instance.database;
    return await db.update(
      'HORARIO',
      horario.toMap(),
      where: 'nhorario = ?',
      whereArgs: [horario.nhorario],
    );
  }

  Future<List<Horario>> getAllHorarios() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT H.*, P.nombre as nombre_profesor, M.descripcion as desc_materia 
      FROM HORARIO H
      JOIN PROFESOR P ON H.nprofesor = P.nprofesor
      JOIN MATERIA M ON H.nmat = M.nmat
      ORDER BY H.hora
    ''');
    return result.map((json) => Horario.fromMap(json)).toList();
  }

  Future<int> deleteHorario(int nhorario) async {
    final db = await instance.database;
    return await db.delete('HORARIO', where: 'nhorario = ?', whereArgs: [nhorario]);
  }

  // --- CRUD ASISTENCIA ---

  Future<int> createAsistencia(Asistencia asistencia) async {
    final db = await instance.database;
    return await db.insert('ASISTENCIA', asistencia.toMap());
  }

  Future<int> updateAsistencia(Asistencia asistencia) async {
    final db = await instance.database;
    return await db.update(
      'ASISTENCIA',
      asistencia.toMap(),
      where: 'idasistencia = ?',
      whereArgs: [asistencia.idasistencia],
    );
  }

  Future<List<Asistencia>> getAllAsistencias() async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT A.*, H.hora, P.nombre as nombre_profesor, M.descripcion as desc_materia
      FROM ASISTENCIA A
      JOIN HORARIO H ON A.nhorario = H.nhorario
      JOIN PROFESOR P ON H.nprofesor = P.nprofesor
      JOIN MATERIA M ON H.nmat = M.nmat
      ORDER BY A.fecha DESC, H.hora
    ''');
    return result.map((json) => Asistencia.fromMap(json)).toList();
  }

  Future<int> deleteAsistencia(int idasistencia) async {
    final db = await instance.database;
    return await db.delete('ASISTENCIA', where: 'idasistencia = ?', whereArgs: [idasistencia]);
  }


  // --- CONSULTAS ESPECÍFICAS ---

  /* 1. Filtrar por nombre del profesor */
  Future<List<Profesor>> searchProfesoresPorNombre(String nombre) async {
    final db = await instance.database;
    final result = await db.query(
      'PROFESOR',
      where: 'nombre LIKE ?',
      whereArgs: ['%$nombre%'], // Busca coincidencias parciales
      orderBy: 'nombre',
    );
    return result.map((json) => Profesor.fromMap(json)).toList();
  }

  /* 2. Filtrar por materia (descripción) */
  Future<List<Materia>> searchMateriasPorDescripcion(String descripcion) async {
    final db = await instance.database;
    final result = await db.query(
      'MATERIA',
      where: 'descripcion LIKE ?',
      whereArgs: ['%$descripcion%'],
      orderBy: 'descripcion',
    );
    return result.map((json) => Materia.fromMap(json)).toList();
  }

  /* 3. Visualizar solo las faltas de un profesor en particular */
  Future<List<Asistencia>> getFaltasPorProfesor(String nprofesor) async {
    final db = await instance.database;
    final result = await db.rawQuery('''
      SELECT A.*, M.descripcion as desc_materia, H.hora
      FROM ASISTENCIA A
      JOIN HORARIO H ON A.nhorario = H.nhorario
      JOIN MATERIA M ON H.nmat = M.nmat
      WHERE H.nprofesor = ? AND A.asistencia = 0 
      ORDER BY A.fecha DESC
    ''', [nprofesor]);

    return result.map((json) => Asistencia.fromMap(json)).toList();
  }
}