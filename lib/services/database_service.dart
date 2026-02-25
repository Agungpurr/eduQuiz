import 'package:sqflite/sqflite.dart';
import 'package:path/path.dart';
import 'package:uuid/uuid.dart';
import '../models/user_model.dart';
import '../models/soal_model.dart';
import '../models/hasil_model.dart';

class DatabaseService {
  static final DatabaseService _instance = DatabaseService._internal();
  factory DatabaseService() => _instance;
  DatabaseService._internal();

  static Database? _db;
  final _uuid = const Uuid();

  Future<Database> get db async {
    _db ??= await _initDb();
    return _db!;
  }

  Future<Database> _initDb() async {
    final path = join(await getDatabasesPath(), 'eduquiz.db');
    return openDatabase(
      path,
      version: 1,
      onCreate: _onCreate,
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    // Users table
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        nama TEXT NOT NULL,
        username TEXT UNIQUE NOT NULL,
        password TEXT NOT NULL,
        role TEXT NOT NULL,
        kelas TEXT,
        no_absen TEXT,
        created_at INTEGER NOT NULL
      )
    ''');

    // Soal table
    await db.execute('''
      CREATE TABLE soal (
        id TEXT PRIMARY KEY,
        pertanyaan TEXT NOT NULL,
        pilihan_a TEXT NOT NULL,
        pilihan_b TEXT NOT NULL,
        pilihan_c TEXT NOT NULL,
        pilihan_d TEXT NOT NULL,
        jawaban_benar INTEGER NOT NULL,
        mapel TEXT NOT NULL,
        kelas TEXT NOT NULL,
        tingkat TEXT NOT NULL,
        poin INTEGER NOT NULL,
        created_at INTEGER NOT NULL
      )
    ''');

    // Aturan table
    await db.execute('''
      CREATE TABLE aturan (
        id TEXT PRIMARY KEY,
        kelas TEXT NOT NULL,
        mapel TEXT NOT NULL,
        jumlah_soal INTEGER NOT NULL DEFAULT 10,
        durasi_menit INTEGER NOT NULL DEFAULT 30,
        min_poin INTEGER NOT NULL DEFAULT 60,
        acak INTEGER NOT NULL DEFAULT 1,
        updated_at INTEGER NOT NULL,
        UNIQUE(kelas, mapel)
      )
    ''');

    // Hasil table
    await db.execute('''
      CREATE TABLE hasil (
        id TEXT PRIMARY KEY,
        siswa_id TEXT NOT NULL,
        siswa_nama TEXT NOT NULL,
        siswa_kelas TEXT NOT NULL,
        mapel TEXT NOT NULL,
        total_soal INTEGER NOT NULL,
        jawaban_benar INTEGER NOT NULL,
        total_poin INTEGER NOT NULL,
        maksimal_poin INTEGER NOT NULL,
        durasi_detik INTEGER NOT NULL,
        selesai_at INTEGER NOT NULL
      )
    ''');

    // Detail jawaban table
    await db.execute('''
      CREATE TABLE detail_jawaban (
        id INTEGER PRIMARY KEY AUTOINCREMENT,
        hasil_id TEXT NOT NULL,
        soal_id TEXT NOT NULL,
        pertanyaan TEXT NOT NULL,
        jawaban_siswa TEXT NOT NULL,
        jawaban_benar TEXT NOT NULL,
        benar INTEGER NOT NULL,
        poin INTEGER NOT NULL
      )
    ''');

    // Seed default guru account
    await db.insert('users', {
      'id': _uuid.v4(),
      'nama': 'Guru Admin',
      'username': 'guru',
      'password': 'guru123',
      'role': 'guru',
      'kelas': null,
      'no_absen': null,
      'created_at': DateTime.now().millisecondsSinceEpoch,
    });

    // Seed some default soal
    await _seedSoal(db);
    await _seedAturan(db);
  }

  Future<void> _seedSoal(Database db) async {
    final soalList = [
      // Matematika Kelas 4
      {
        'id': _uuid.v4(),
        'pertanyaan': '24 × 5 = ...',
        'pilihan_a': '100',
        'pilihan_b': '110',
        'pilihan_c': '120',
        'pilihan_d': '130',
        'jawaban_benar': 2,
        'mapel': 'Matematika',
        'kelas': '4',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Berapa hasil dari 48 ÷ 6?',
        'pilihan_a': '6',
        'pilihan_b': '7',
        'pilihan_c': '8',
        'pilihan_d': '9',
        'jawaban_benar': 2,
        'mapel': 'Matematika',
        'kelas': '4',
        'tingkat': 'mudah',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Pecahan 3/4 sama dengan ...',
        'pilihan_a': '0,5',
        'pilihan_b': '0,6',
        'pilihan_c': '0,75',
        'pilihan_d': '0,8',
        'jawaban_benar': 2,
        'mapel': 'Matematika',
        'kelas': '4',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      // IPA Kelas 4
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Hewan yang berkembang biak dengan bertelur disebut ...',
        'pilihan_a': 'Vivipar',
        'pilihan_b': 'Ovipar',
        'pilihan_c': 'Ovovivipar',
        'pilihan_d': 'Uniseluler',
        'jawaban_benar': 1,
        'mapel': 'IPA',
        'kelas': '4',
        'tingkat': 'mudah',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Bagian tumbuhan yang berfungsi menyerap air adalah ...',
        'pilihan_a': 'Daun',
        'pilihan_b': 'Batang',
        'pilihan_c': 'Akar',
        'pilihan_d': 'Bunga',
        'jawaban_benar': 2,
        'mapel': 'IPA',
        'kelas': '4',
        'tingkat': 'mudah',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      // Matematika Kelas 5
      {
        'id': _uuid.v4(),
        'pertanyaan': 'FPB dari 24 dan 36 adalah ...',
        'pilihan_a': '6',
        'pilihan_b': '12',
        'pilihan_c': '18',
        'pilihan_d': '24',
        'jawaban_benar': 1,
        'mapel': 'Matematika',
        'kelas': '5',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': 'KPK dari 4 dan 6 adalah ...',
        'pilihan_a': '12',
        'pilihan_b': '18',
        'pilihan_c': '24',
        'pilihan_d': '36',
        'jawaban_benar': 0,
        'mapel': 'Matematika',
        'kelas': '5',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Luas persegi dengan sisi 7 cm adalah ...',
        'pilihan_a': '28 cm²',
        'pilihan_b': '42 cm²',
        'pilihan_c': '49 cm²',
        'pilihan_d': '56 cm²',
        'jawaban_benar': 2,
        'mapel': 'Matematika',
        'kelas': '5',
        'tingkat': 'mudah',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      // IPA Kelas 5
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Proses fotosintesis menghasilkan ...',
        'pilihan_a': 'CO2 dan Air',
        'pilihan_b': 'O2 dan Glukosa',
        'pilihan_c': 'N2 dan Glukosa',
        'pilihan_d': 'H2 dan Oksigen',
        'jawaban_benar': 1,
        'mapel': 'IPA',
        'kelas': '5',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Planet terdekat dengan matahari adalah ...',
        'pilihan_a': 'Venus',
        'pilihan_b': 'Bumi',
        'pilihan_c': 'Merkurius',
        'pilihan_d': 'Mars',
        'jawaban_benar': 2,
        'mapel': 'IPA',
        'kelas': '5',
        'tingkat': 'mudah',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      // Matematika Kelas 6
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Volume kubus dengan rusuk 5 cm adalah ...',
        'pilihan_a': '25 cm³',
        'pilihan_b': '75 cm³',
        'pilihan_c': '100 cm³',
        'pilihan_d': '125 cm³',
        'jawaban_benar': 3,
        'mapel': 'Matematika',
        'kelas': '6',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      {
        'id': _uuid.v4(),
        'pertanyaan': '25% dari 200 adalah ...',
        'pilihan_a': '40',
        'pilihan_b': '50',
        'pilihan_c': '60',
        'pilihan_d': '75',
        'jawaban_benar': 1,
        'mapel': 'Matematika',
        'kelas': '6',
        'tingkat': 'mudah',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
      // IPA Kelas 6
      {
        'id': _uuid.v4(),
        'pertanyaan': 'Sistem peredaran darah manusia terdiri dari ...',
        'pilihan_a': 'Jantung dan Paru-paru',
        'pilihan_b': 'Jantung, Pembuluh Darah, dan Darah',
        'pilihan_c': 'Ginjal dan Hati',
        'pilihan_d': 'Otak dan Sumsum Tulang',
        'jawaban_benar': 1,
        'mapel': 'IPA',
        'kelas': '6',
        'tingkat': 'sedang',
        'poin': 10,
        'created_at': DateTime.now().millisecondsSinceEpoch,
      },
    ];

    for (var soal in soalList) {
      await db.insert('soal', soal);
    }
  }

  Future<void> _seedAturan(Database db) async {
    final mapel = ['Matematika', 'IPA', 'IPS', 'B.Indonesia', 'B.Inggris'];
    final kelas = ['4', '5', '6'];
    for (var k in kelas) {
      for (var m in mapel) {
        await db.insert('aturan', {
          'id': _uuid.v4(),
          'kelas': k,
          'mapel': m,
          'jumlah_soal': 5,
          'durasi_menit': 15,
          'min_poin': 60,
          'acak': 1,
          'updated_at': DateTime.now().millisecondsSinceEpoch,
        });
      }
    }
  }

  // ===== USER METHODS =====
  Future<UserModel?> login(String username, String password) async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'username = ? AND password = ?',
      whereArgs: [username, password],
    );
    if (result.isEmpty) return null;
    return UserModel.fromMap(result.first);
  }

  Future<List<UserModel>> getAllSiswa() async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'role = ?',
      whereArgs: ['siswa'],
      orderBy: 'kelas ASC, no_absen ASC',
    );
    return result.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<List<UserModel>> getSiswaByKelas(String kelas) async {
    final database = await db;
    final result = await database.query(
      'users',
      where: 'role = ? AND kelas = ?',
      whereArgs: ['siswa', kelas],
      orderBy: 'no_absen ASC',
    );
    return result.map((e) => UserModel.fromMap(e)).toList();
  }

  Future<String> addSiswa(UserModel user) async {
    final database = await db;
    await database.insert('users', user.toMap());
    return user.id;
  }

  Future<void> updateSiswa(UserModel user) async {
    final database = await db;
    await database.update(
      'users',
      user.toMap(),
      where: 'id = ?',
      whereArgs: [user.id],
    );
  }

  Future<void> deleteSiswa(String id) async {
    final database = await db;
    await database.delete('users', where: 'id = ?', whereArgs: [id]);
  }

  Future<bool> isUsernameExist(String username, {String? excludeId}) async {
    final database = await db;
    final result = await database.query(
      'users',
      where: excludeId != null ? 'username = ? AND id != ?' : 'username = ?',
      whereArgs: excludeId != null ? [username, excludeId] : [username],
    );
    return result.isNotEmpty;
  }

  // ===== SOAL METHODS =====
  Future<List<SoalModel>> getAllSoal({String? kelas, String? mapel}) async {
    final database = await db;
    String? where;
    List<String>? whereArgs;

    if (kelas != null && mapel != null) {
      where = 'kelas = ? AND mapel = ?';
      whereArgs = [kelas, mapel];
    } else if (kelas != null) {
      where = 'kelas = ?';
      whereArgs = [kelas];
    } else if (mapel != null) {
      where = 'mapel = ?';
      whereArgs = [mapel];
    }

    final result = await database.query(
      'soal',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'kelas ASC, mapel ASC, created_at DESC',
    );
    return result.map((e) => SoalModel.fromMap(e)).toList();
  }

  Future<List<SoalModel>> getSoalForQuiz(
      String kelas, String mapel, int jumlah, bool acak) async {
    final database = await db;
    final result = await database.query(
      'soal',
      where: 'kelas = ? AND mapel = ?',
      whereArgs: [kelas, mapel],
      orderBy: acak ? 'RANDOM()' : 'created_at ASC',
      limit: jumlah,
    );
    return result.map((e) => SoalModel.fromMap(e)).toList();
  }

  Future<void> addSoal(SoalModel soal) async {
    final database = await db;
    await database.insert('soal', soal.toMap());
  }

  Future<void> updateSoal(SoalModel soal) async {
    final database = await db;
    await database
        .update('soal', soal.toMap(), where: 'id = ?', whereArgs: [soal.id]);
  }

  Future<void> deleteSoal(String id) async {
    final database = await db;
    await database.delete('soal', where: 'id = ?', whereArgs: [id]);
  }

  // ===== ATURAN METHODS =====
  Future<List<AturanModel>> getAllAturan() async {
    final database = await db;
    final result =
        await database.query('aturan', orderBy: 'kelas ASC, mapel ASC');
    return result.map((e) => AturanModel.fromMap(e)).toList();
  }

  Future<AturanModel?> getAturan(String kelas, String mapel) async {
    final database = await db;
    final result = await database.query(
      'aturan',
      where: 'kelas = ? AND mapel = ?',
      whereArgs: [kelas, mapel],
    );
    if (result.isEmpty) return null;
    return AturanModel.fromMap(result.first);
  }

  Future<void> upsertAturan(AturanModel aturan) async {
    final database = await db;
    await database.insert(
      'aturan',
      aturan.toMap(),
      conflictAlgorithm: ConflictAlgorithm.replace,
    );
  }

  Future<void> deleteAturan(String id) async {
    final database = await db;
    await database.delete('aturan', where: 'id = ?', whereArgs: [id]);
  }

  // ===== HASIL METHODS =====
  Future<void> saveHasil(HasilModel hasil) async {
    final database = await db;
    await database.insert('hasil', hasil.toMap());
    for (var detail in hasil.detailJawaban) {
      await database.insert('detail_jawaban', detail.toMap(hasil.id));
    }
  }

  Future<List<HasilModel>> getHasilBySiswa(String siswaId) async {
    final database = await db;
    final hasilList = await database.query(
      'hasil',
      where: 'siswa_id = ?',
      whereArgs: [siswaId],
      orderBy: 'selesai_at DESC',
    );
    List<HasilModel> result = [];
    for (var h in hasilList) {
      final detail = await _getDetailJawaban(h['id'] as String);
      result.add(HasilModel.fromMap(h, detail));
    }
    return result;
  }

  Future<List<HasilModel>> getAllHasil({String? kelas, String? mapel}) async {
    final database = await db;
    String? where;
    List<String>? whereArgs;

    if (kelas != null && mapel != null) {
      where = 'siswa_kelas = ? AND mapel = ?';
      whereArgs = [kelas, mapel];
    } else if (kelas != null) {
      where = 'siswa_kelas = ?';
      whereArgs = [kelas];
    } else if (mapel != null) {
      where = 'mapel = ?';
      whereArgs = [mapel];
    }

    final hasilList = await database.query(
      'hasil',
      where: where,
      whereArgs: whereArgs,
      orderBy: 'selesai_at DESC',
    );

    List<HasilModel> result = [];
    for (var h in hasilList) {
      final detail = await _getDetailJawaban(h['id'] as String);
      result.add(HasilModel.fromMap(h, detail));
    }
    return result;
  }

  Future<List<DetailJawaban>> _getDetailJawaban(String hasilId) async {
    final database = await db;
    final result = await database.query(
      'detail_jawaban',
      where: 'hasil_id = ?',
      whereArgs: [hasilId],
    );
    return result.map((e) => DetailJawaban.fromMap(e)).toList();
  }

  Future<HasilModel?> getHasilById(String id) async {
    final database = await db;
    final result =
        await database.query('hasil', where: 'id = ?', whereArgs: [id]);
    if (result.isEmpty) return null;
    final detail = await _getDetailJawaban(id);
    return HasilModel.fromMap(result.first, detail);
  }
}
