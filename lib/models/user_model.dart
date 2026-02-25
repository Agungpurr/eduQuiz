// models/user_model.dart
class UserModel {
  final String id;
  final String nama;
  final String username;
  final String password;
  final String role; // 'guru' or 'siswa'
  final String? kelas; // untuk siswa: '4', '5', '6'
  final String? noAbsen;
  final DateTime createdAt;

  UserModel({
    required this.id,
    required this.nama,
    required this.username,
    required this.password,
    required this.role,
    this.kelas,
    this.noAbsen,
    required this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'nama': nama,
      'username': username,
      'password': password,
      'role': role,
      'kelas': kelas,
      'no_absen': noAbsen,
      'created_at': createdAt.millisecondsSinceEpoch,
    };
  }

  factory UserModel.fromMap(Map<String, dynamic> map) {
    return UserModel(
      id: map['id'],
      nama: map['nama'],
      username: map['username'],
      password: map['password'],
      role: map['role'],
      kelas: map['kelas'],
      noAbsen: map['no_absen'],
      createdAt: DateTime.fromMillisecondsSinceEpoch(map['created_at']),
    );
  }

  UserModel copyWith({
    String? nama,
    String? username,
    String? password,
    String? kelas,
    String? noAbsen,
  }) {
    return UserModel(
      id: id,
      nama: nama ?? this.nama,
      username: username ?? this.username,
      password: password ?? this.password,
      role: role,
      kelas: kelas ?? this.kelas,
      noAbsen: noAbsen ?? this.noAbsen,
      createdAt: createdAt,
    );
  }
}
