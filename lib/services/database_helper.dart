import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import '../models/user_model.dart';
import '../models/crime_report_model.dart';
import '../models/evidence_model.dart';
import '../models/investigation_note_model.dart';

class DatabaseHelper {
  static final DatabaseHelper instance = DatabaseHelper._init();
  static Database? _database;

  DatabaseHelper._init();

  Future<Database> get database async {
    if (_database != null) return _database!;
    _database = await _initDB('crime_management.db');
    return _database!;
  }

  Future<Database> _initDB(String filePath) async {
    final dbPath = await getDatabasesPath();
    final path = join(dbPath, filePath);

    return await openDatabase(
      path,
      version: 2, // Upgraded version
      onCreate: _createDB,
      onUpgrade: _onUpgrade,
    );
  }

  Future _onUpgrade(Database db, int oldVersion, int newVersion) async {
    if (oldVersion < 2) {
      await db.execute('ALTER TABLE users ADD COLUMN profile_pic TEXT');
    }
  }

  Future _createDB(Database db, int version) async {
    const idType = 'INTEGER PRIMARY KEY AUTOINCREMENT';
    const textType = 'TEXT NOT NULL';
    const intType = 'INTEGER NOT NULL';
    const floatType = 'REAL NOT NULL';
    const nullableIntType = 'INTEGER';

    await db.execute('''
      CREATE TABLE users (
        id $idType,
        name $textType,
        email $textType UNIQUE,
        password $textType,
        role $textType,
        phone $textType,
        profile_pic TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE reports (
        id $idType,
        citizen_id $intType,
        officer_id $nullableIntType,
        category $textType,
        description $textType,
        latitude $floatType,
        longitude $floatType,
        status $textType,
        timestamp $textType,
        FOREIGN KEY (citizen_id) REFERENCES users (id),
        FOREIGN KEY (officer_id) REFERENCES users (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE evidence (
        id $idType,
        report_id $intType,
        image_path $textType,
        FOREIGN KEY (report_id) REFERENCES reports (id)
      )
    ''');

    await db.execute('''
      CREATE TABLE investigation_notes (
        id $idType,
        report_id $intType,
        officer_id $intType,
        note_text $textType,
        timestamp $textType,
        FOREIGN KEY (report_id) REFERENCES reports (id),
        FOREIGN KEY (officer_id) REFERENCES users (id)
      )
    ''');

    // Insert Default Admin
    await db.insert('users', {
      'name': 'Admin User',
      'email': 'admin@system.com',
      'password': 'adminpassword',
      'role': 'Admin',
      'phone': '0000000000'
    });
  }

  // User Operations
  Future<int> createUser(UserModel user) async {
    final db = await instance.database;
    return await db.insert('users', user.toMap());
  }

  Future<UserModel?> getUser(String email, String password) async {
    final db = await instance.database;
    final maps = await db.query(
      'users',
      where: 'email = ? AND password = ?',
      whereArgs: [email, password],
    );

    if (maps.isNotEmpty) {
      return UserModel.fromMap(maps.first);
    }
    return null;
  }

  Future<List<UserModel>> getAllOfficers() async {
    final db = await instance.database;
    final maps = await db.query('users', where: 'role = ?', whereArgs: ['Police']);
    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  Future<List<UserModel>> getAllUsers() async {
    final db = await instance.database;
    final maps = await db.query('users');
    return maps.map((map) => UserModel.fromMap(map)).toList();
  }

  // Crime Report Operations
  Future<int> createReport(CrimeReportModel report) async {
    final db = await instance.database;
    return await db.insert('reports', report.toMap());
  }

  Future<List<CrimeReportModel>> getReportsByCitizen(int citizenId) async {
    final db = await instance.database;
    final maps = await db.query('reports', where: 'citizen_id = ?', whereArgs: [citizenId]);
    return maps.map((map) => CrimeReportModel.fromMap(map)).toList();
  }

  Future<List<CrimeReportModel>> getReportsByOfficer(int officerId) async {
    final db = await instance.database;
    final maps = await db.query('reports', where: 'officer_id = ?', whereArgs: [officerId]);
    return maps.map((map) => CrimeReportModel.fromMap(map)).toList();
  }

  Future<List<CrimeReportModel>> getAllReports() async {
    final db = await instance.database;
    final maps = await db.query('reports');
    return maps.map((map) => CrimeReportModel.fromMap(map)).toList();
  }

  Future<int> updateReportStatus(int reportId, String status) async {
    final db = await instance.database;
    return await db.update(
      'reports',
      {'status': status},
      where: 'id = ?',
      whereArgs: [reportId],
    );
  }

  Future<int> assignOfficer(int reportId, int officerId) async {
    final db = await instance.database;
    return await db.update(
      'reports',
      {'officer_id': officerId, 'status': 'Under Investigation'},
      where: 'id = ?',
      whereArgs: [reportId],
    );
  }

  // Evidence Operations
  Future<int> addEvidence(EvidenceModel evidence) async {
    final db = await instance.database;
    return await db.insert('evidence', evidence.toMap());
  }

  Future<List<EvidenceModel>> getEvidence(int reportId) async {
    final db = await instance.database;
    final maps = await db.query('evidence', where: 'report_id = ?', whereArgs: [reportId]);
    return maps.map((map) => EvidenceModel.fromMap(map)).toList();
  }

  // Investigation Note Operations
  Future<int> addNote(InvestigationNoteModel note) async {
    final db = await instance.database;
    return await db.insert('investigation_notes', note.toMap());
  }

  Future<List<InvestigationNoteModel>> getNotes(int reportId) async {
    final db = await instance.database;
    final maps = await db.query('investigation_notes', where: 'report_id = ?', whereArgs: [reportId]);
    return maps.map((map) => InvestigationNoteModel.fromMap(map)).toList();
  }

  Future<int> updateUser(UserModel user) async {
    final db = await instance.database;
    return await db.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future close() async {
    final db = await instance.database;
    db.close();
  }
}
