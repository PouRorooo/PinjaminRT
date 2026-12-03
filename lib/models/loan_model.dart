class LoanModel {
  final String id;
  final String userId;
  final String userName;
  final String itemId;
  final String itemName;
  final int jumlah;
  final DateTime tglMulai;
  final DateTime tglSelesai;
  final String status; // 'Menunggu' | 'Disetujui' | 'Dipinjam' | 'Dikembalikan' | 'Ditolak'
  final String keperluan;
  final String catatan;
  final String? fotoAwal;
  final String? fotoAkhir;
  final DateTime createdAt;
  final DateTime updatedAt;

  const LoanModel({
    required this.id,
    required this.userId,
    required this.userName,
    required this.itemId,
    required this.itemName,
    required this.jumlah,
    required this.tglMulai,
    required this.tglSelesai,
    required this.status,
    required this.keperluan,
    required this.catatan,
    this.fotoAwal,
    this.fotoAkhir,
    required this.createdAt,
    required this.updatedAt,
  });

  bool get isActive => status == 'Disetujui' || status == 'Dipinjam';

  bool get isDocumentationIncomplete =>
      (status == 'Dipinjam' && (fotoAwal == null || fotoAwal!.isEmpty)) ||
      (status == 'Dikembalikan' &&
          ((fotoAwal == null || fotoAwal!.isEmpty) ||
              (fotoAkhir == null || fotoAkhir!.isEmpty)));

  bool get isDueTomorrowOrToday {
    if (!isActive) return false;
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final end = DateTime(tglSelesai.year, tglSelesai.month, tglSelesai.day);
    final diff = end.difference(today).inDays;
    return diff <= 1;
  }

  LoanModel copyWith({
    String? status,
    String? catatan,
    String? fotoAwal,
    String? fotoAkhir,
    DateTime? updatedAt,
  }) {
    return LoanModel(
      id: id,
      userId: userId,
      userName: userName,
      itemId: itemId,
      itemName: itemName,
      jumlah: jumlah,
      tglMulai: tglMulai,
      tglSelesai: tglSelesai,
      status: status ?? this.status,
      keperluan: keperluan,
      catatan: catatan ?? this.catatan,
      fotoAwal: fotoAwal ?? this.fotoAwal,
      fotoAkhir: fotoAkhir ?? this.fotoAkhir,
      createdAt: createdAt,
      updatedAt: updatedAt ?? DateTime.now(),
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'userId': userId,
        'userName': userName,
        'itemId': itemId,
        'itemName': itemName,
        'jumlah': jumlah,
        'tglMulai': tglMulai.toIso8601String(),
        'tglSelesai': tglSelesai.toIso8601String(),
        'status': status,
        'keperluan': keperluan,
        'catatan': catatan,
        'fotoAwal': fotoAwal,
        'fotoAkhir': fotoAkhir,
        'createdAt': createdAt.toIso8601String(),
        'updatedAt': updatedAt.toIso8601String(),
      };

  factory LoanModel.fromJson(Map<String, dynamic> json) => LoanModel(
        id: json['id'] as String,
        userId: json['userId'] as String,
        userName: json['userName'] as String? ?? 'Warga RT',
        itemId: json['itemId'] as String,
        itemName: json['itemName'] as String? ?? 'Barang Inventaris',
        jumlah: json['jumlah'] as int,
        tglMulai: DateTime.parse(json['tglMulai'] as String),
        tglSelesai: DateTime.parse(json['tglSelesai'] as String),
        status: json['status'] as String,
        keperluan: json['keperluan'] as String,
        catatan: json['catatan'] as String? ?? '',
        fotoAwal: json['fotoAwal'] as String?,
        fotoAkhir: json['fotoAkhir'] as String?,
        createdAt: DateTime.parse(json['createdAt'] as String),
        updatedAt: DateTime.parse(json['updatedAt'] as String),
      );
}
