import 'dart:io';

import 'package:flutter_test/flutter_test.dart';
import 'package:local_storage/models/catatan.dart';
import 'package:local_storage/services/local_note_database.dart';
import 'package:path/path.dart' as p;
import 'package:sqflite_common_ffi/sqflite_ffi.dart';

void main() {
  setUpAll(() {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  });

  Catatan buat(
    String judul,
    DateTime waktu, {
    int? id,
    String kategori = 'Ide',
  }) {
    return Catatan(
      id: id,
      judul: judul,
      isi: 'Isi untuk $judul',
      kategori: kategori,
      dibuat: waktu,
      diperbarui: waktu,
    );
  }

  test('CRUD SQLite dan urutan catatan terbaru', () async {
    final LocalNoteDatabase db = LocalNoteDatabase(
      lokasiKhusus: inMemoryDatabasePath,
    );
    addTearDown(db.tutup);
    final DateTime t1 = DateTime(2026, 12, 22, 8);
    final DateTime t2 = DateTime(2026, 12, 22, 9);
    final int id1 = await db.tambah(
      buat('Catatan pertama', t1, kategori: 'Belajar'),
    );
    final int id2 = await db.tambah(
      buat('Catatan kedua', t2, kategori: 'Tugas'),
    );

    List<Catatan> semua = await db.ambilSemua();
    expect(semua.map((Catatan c) => c.judul), <String>[
      'Catatan kedua',
      'Catatan pertama',
    ]);
    expect(semua.first.id, id2);
    expect(semua.first.kategori, 'Tugas');

    final int diubah = await db.perbarui(
      buat(
        'Catatan pertama diperbarui',
        DateTime(2026, 12, 22, 10),
        id: id1,
        kategori: 'Ide',
      ),
    );
    expect(diubah, 1);
    semua = await db.ambilSemua();
    expect(semua.first.judul, 'Catatan pertama diperbarui');
    expect(semua.first.id, id1);
    expect(semua.last.judul, 'Catatan kedua');

    expect(await db.hapus(id1), 1);
    semua = await db.ambilSemua();
    expect(semua.map((Catatan c) => c.id), <int>[id2]);
    await expectLater(db.perbarui(buat('Tanpa id', t2)), throwsArgumentError);
  });

  test('data tetap ada setelah database ditutup dan dibuka kembali', () async {
    final Directory folder = await Directory.systemTemp.createTemp(
      'localnote_test_',
    );
    final String path = p.join(folder.path, 'localnote_persistensi.db');
    final LocalNoteDatabase dbPertama = LocalNoteDatabase(lokasiKhusus: path);
    await dbPertama.tambah(
      buat(
        'Tetap ada setelah restart',
        DateTime(2026, 12, 22, 11),
        kategori: 'Pribadi',
      ),
    );
    await dbPertama.tutup();

    final LocalNoteDatabase dbKedua = LocalNoteDatabase(lokasiKhusus: path);
    final List<Catatan> setelahBukaUlang = await dbKedua.ambilSemua();
    expect(setelahBukaUlang, hasLength(1));
    expect(setelahBukaUlang.single.judul, 'Tetap ada setelah restart');
    expect(setelahBukaUlang.single.kategori, 'Pribadi');
    await dbKedua.tutup();
    await folder.delete(recursive: true);
  });
}
