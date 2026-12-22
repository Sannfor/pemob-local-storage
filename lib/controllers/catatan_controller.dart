import 'package:get/get.dart';

import '../models/catatan.dart';
import '../services/local_note_database.dart';

class CatatanController extends GetxController {
  CatatanController(this._database);

  final LocalNoteDatabase _database;

  final RxList<Catatan> daftar = <Catatan>[].obs;
  final RxBool sedangMemuat = true.obs;
  final RxnString pesanGalat = RxnString();
  final RxString kueri = ''.obs;
  final RxString kategoriAktif = 'Semua'.obs;

  static const List<String> filterKategori = <String>[
    'Semua',
    'Ide',
    'Tugas',
    'Belajar',
    'Pribadi',
  ];

  @override
  void onInit() {
    super.onInit();
    muat();
  }

  List<Catatan> get tampil {
    final String q = kueri.value.trim().toLowerCase();
    return daftar
        .where((Catatan item) {
          final bool cocokKategori =
              kategoriAktif.value == 'Semua' ||
              item.kategori == kategoriAktif.value;
          final bool cocokKueri =
              q.isEmpty ||
              item.judul.toLowerCase().contains(q) ||
              item.isi.toLowerCase().contains(q);
          return cocokKategori && cocokKueri;
        })
        .toList(growable: false);
  }

  Future<void> muat() async {
    sedangMemuat.value = true;
    pesanGalat.value = null;
    try {
      daftar.assignAll(await _database.ambilSemua());
    } catch (error) {
      pesanGalat.value = 'Catatan lokal gagal dibaca: $error';
    } finally {
      sedangMemuat.value = false;
    }
  }

  Future<void> simpan(Catatan catatan) async {
    if (catatan.id == null) {
      await _database.tambah(catatan);
    } else {
      await _database.perbarui(catatan);
    }
    await muat();
  }

  Future<void> hapus(int id) async {
    await _database.hapus(id);
    await muat();
  }

  void ubahKueri(String nilai) => kueri.value = nilai;

  void ubahKategori(String nilai) => kategoriAktif.value = nilai;
}
