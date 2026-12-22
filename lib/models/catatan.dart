/// Model catatan yang disimpan sebagai baris tabel SQLite `catatan`.
class Catatan {
  const Catatan({
    this.id,
    required this.judul,
    required this.isi,
    required this.kategori,
    required this.dibuat,
    required this.diperbarui,
  });

  final int? id;
  final String judul;
  final String isi;
  final String kategori;
  final DateTime dibuat;
  final DateTime diperbarui;

  Map<String, Object?> keMap() {
    return <String, Object?>{
      if (id != null) 'id': id,
      'judul': judul,
      'isi': isi,
      'kategori': kategori,
      'dibuat': dibuat.millisecondsSinceEpoch,
      'diperbarui': diperbarui.millisecondsSinceEpoch,
    };
  }

  factory Catatan.dariMap(Map<String, Object?> map) {
    return Catatan(
      id: map['id'] as int?,
      judul: map['judul'] as String? ?? '',
      isi: map['isi'] as String? ?? '',
      kategori: map['kategori'] as String? ?? 'Pribadi',
      dibuat: DateTime.fromMillisecondsSinceEpoch(map['dibuat'] as int? ?? 0),
      diperbarui: DateTime.fromMillisecondsSinceEpoch(
        map['diperbarui'] as int? ?? 0,
      ),
    );
  }

  Catatan salinDengan({
    int? id,
    String? judul,
    String? isi,
    String? kategori,
    DateTime? dibuat,
    DateTime? diperbarui,
  }) {
    return Catatan(
      id: id ?? this.id,
      judul: judul ?? this.judul,
      isi: isi ?? this.isi,
      kategori: kategori ?? this.kategori,
      dibuat: dibuat ?? this.dibuat,
      diperbarui: diperbarui ?? this.diperbarui,
    );
  }

  static const List<String> kategoriTersedia = <String>[
    'Ide',
    'Tugas',
    'Belajar',
    'Pribadi',
  ];
}
