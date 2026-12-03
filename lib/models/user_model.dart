class UserModel {
  final String id;
  final String nama;
  final String nomorWhatsApp;
  final String alamat;
  final String rt;
  final String role; // 'warga' | 'pengurus'
  final String password;
  final bool verified;
  final DateTime joinedAt;
  final int totalLoans;

  const UserModel({
    required this.id,
    required this.nama,
    required this.nomorWhatsApp,
    required this.alamat,
    required this.rt,
    required this.role,
    required this.password,
    required this.verified,
    required this.joinedAt,
    required this.totalLoans,
  });

  bool get isPengurus => role == 'pengurus';

  UserModel copyWith({
    String? nama,
    String? nomorWhatsApp,
    String? alamat,
    String? rt,
    String? role,
    String? password,
    bool? verified,
    int? totalLoans,
  }) {
    return UserModel(
      id: id,
      nama: nama ?? this.nama,
      nomorWhatsApp: nomorWhatsApp ?? this.nomorWhatsApp,
      alamat: alamat ?? this.alamat,
      rt: rt ?? this.rt,
      role: role ?? this.role,
      password: password ?? this.password,
      verified: verified ?? this.verified,
      joinedAt: joinedAt,
      totalLoans: totalLoans ?? this.totalLoans,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'nomorWhatsApp': nomorWhatsApp,
        'alamat': alamat,
        'rt': rt,
        'role': role,
        'password': password,
        'verified': verified,
        'joinedAt': joinedAt.toIso8601String(),
        'totalLoans': totalLoans,
      };

  factory UserModel.fromJson(Map<String, dynamic> json) => UserModel(
        id: json['id'] as String,
        nama: json['nama'] as String,
        nomorWhatsApp: json['nomorWhatsApp'] as String,
        alamat: json['alamat'] as String,
        rt: json['rt'] as String,
        role: json['role'] as String,
        password: json['password'] as String,
        verified: json['verified'] as bool? ?? true,
        joinedAt: DateTime.parse(json['joinedAt'] as String),
        totalLoans: json['totalLoans'] as int? ?? 0,
      );
}
