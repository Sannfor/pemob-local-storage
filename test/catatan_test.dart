import 'package:flutter_test/flutter_test.dart';
import 'package:local_storage/models/catatan.dart';
import 'package:local_storage/utils/format_catatan.dart';

void main() {
  test('Catatan dikonversi bolak-balik melalui Map SQLite', () {
    final Catatan awal = Catatan(
      id: 7,
      judul: 'Belajar SQLite',
      isi: 'Membuat tabel catatan.',
      kategori: 'Belajar',
      dibuat: DateTime(2026, 12, 22, 9, 30),
      diperbarui: DateTime(2026, 12, 22, 10, 45),
    );

    final Map<String, Object?> map = awal.keMap();
    final Catatan hasil = Catatan.dariMap(map);

    expect(map['id'], 7);
    expect(map['dibuat'], awal.dibuat.millisecondsSinceEpoch);
    expect(hasil.id, 7);
    expect(hasil.judul, 'Belajar SQLite');
    expect(hasil.isi, 'Membuat tabel catatan.');
    expect(hasil.kategori, 'Belajar');
    expect(hasil.dibuat, awal.dibuat);
    expect(hasil.diperbarui, awal.diperbarui);
  });

  test('salinDengan mempertahankan field yang tidak diubah', () {
    final DateTime dibuat = DateTime(2026, 12, 22, 8);
    final Catatan awal = Catatan(
      id: 2,
      judul: 'Judul lama',
      isi: 'Isi lama',
      kategori: 'Ide',
      dibuat: dibuat,
      diperbarui: dibuat,
    );
    final DateTime diubah = DateTime(2026, 12, 22, 9);
    final Catatan baru = awal.salinDengan(
      judul: 'Judul baru',
      diperbarui: diubah,
    );

    expect(baru.id, 2);
    expect(baru.judul, 'Judul baru');
    expect(baru.isi, 'Isi lama');
    expect(baru.dibuat, dibuat);
    expect(baru.diperbarui, diubah);
  });

  test('format tanggal memakai bulan Indonesia', () {
    expect(formatTanggal(DateTime(2026, 12, 22, 9, 5)), '22 Des 2026 · 09.05');
  });
}
