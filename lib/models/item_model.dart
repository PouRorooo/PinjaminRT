class ItemModel {
  final String id;
  final String nama;
  final String kategori; // 'Kursi' | 'Meja' | 'Perlengkapan'
  final int total;
  final int reserved;
  final String kondisi; // 'Baik' | 'Dalam Perbaikan'
  final String lokasi;
  final int maxPerLoan;
  final String deskripsi;
  final String art; // icon key: 'chair' | 'table' | 'tent' | 'speaker' | 'projector' | 'mat'

  const ItemModel({
    required this.id,
    required this.nama,
    required this.kategori,
    required this.total,
    required this.reserved,
    required this.kondisi,
    required this.lokasi,
    required this.maxPerLoan,
    required this.deskripsi,
    required this.art,
  });

  int get tersedia => (total - reserved).clamp(0, total);

  String get statusLabel {
    if (kondisi == 'Dalam Perbaikan') return 'Dalam Perbaikan';
    if (tersedia <= 0) return 'Dipinjam';
    return 'Tersedia';
  }

  bool get canBeBorrowed => kondisi != 'Dalam Perbaikan' && tersedia > 0;

  ItemModel copyWith({
    String? nama,
    String? kategori,
    int? total,
    int? reserved,
    String? kondisi,
    String? lokasi,
    int? maxPerLoan,
    String? deskripsi,
    String? art,
  }) {
    return ItemModel(
      id: id,
      nama: nama ?? this.nama,
      kategori: kategori ?? this.kategori,
      total: total ?? this.total,
      reserved: reserved ?? this.reserved,
      kondisi: kondisi ?? this.kondisi,
      lokasi: lokasi ?? this.lokasi,
      maxPerLoan: maxPerLoan ?? this.maxPerLoan,
      deskripsi: deskripsi ?? this.deskripsi,
      art: art ?? this.art,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'nama': nama,
        'kategori': kategori,
        'total': total,
        'reserved': reserved,
        'kondisi': kondisi,
        'lokasi': lokasi,
        'maxPerLoan': maxPerLoan,
        'deskripsi': deskripsi,
        'art': art,
      };

  factory ItemModel.fromJson(Map<String, dynamic> json) => ItemModel(
        id: json['id'] as String,
        nama: json['nama'] as String,
        kategori: json['kategori'] as String,
        total: json['total'] as int,
        reserved: json['reserved'] as int,
        kondisi: json['kondisi'] as String,
        lokasi: json['lokasi'] as String,
        maxPerLoan: json['maxPerLoan'] as int,
        deskripsi: json['deskripsi'] as String,
        art: json['art'] as String? ?? 'chair',
      );
}
