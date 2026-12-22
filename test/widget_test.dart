import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:get/get.dart';
import 'package:local_storage/controllers/catatan_controller.dart';
import 'package:local_storage/controllers/preferensi_controller.dart';
import 'package:local_storage/main.dart';
import 'package:local_storage/models/catatan.dart';
import 'package:local_storage/services/local_note_database.dart';
import 'package:local_storage/services/preference_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan palsu untuk widget test. Logika SQLite asli diuji pada
/// `local_database_test.dart` dengan sqflite_common_ffi.
class FakeDatabase extends LocalNoteDatabase {
  final List<Catatan> isi = <Catatan>[];
  int _idBerikutnya = 0;
  int panggilPerbarui = 0;
  int panggilHapus = 0;
  int panggilAmbil = 0;
  int _tambahDipanggil = 0;
  int get jumlahTambahDipanggil => _tambahDipanggil;

  @override
  Future<int> tambah(Catatan catatan) async {
    _tambahDipanggil++;
    final int id = ++_idBerikutnya;
    isi.add(catatan.salinDengan(id: id));
    return id;
  }

  @override
  Future<List<Catatan>> ambilSemua() async {
    panggilAmbil++;
    final List<Catatan> urut = List<Catatan>.from(isi)
      ..sort((Catatan a, Catatan b) => b.diperbarui.compareTo(a.diperbarui));
    return urut;
  }

  @override
  Future<int> perbarui(Catatan catatan) async {
    panggilPerbarui++;
    final int index = isi.indexWhere((Catatan c) => c.id == catatan.id);
    if (index < 0) return 0;
    isi[index] = catatan;
    return 1;
  }

  @override
  Future<int> hapus(int id) async {
    panggilHapus++;
    final int sebelum = isi.length;
    isi.removeWhere((Catatan c) => c.id == id);
    return sebelum - isi.length;
  }
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  Future<FakeDatabase> siapkan(WidgetTester tester) async {
    SharedPreferences.setMockInitialValues(<String, Object>{});
    final SharedPreferences prefs = await SharedPreferences.getInstance();
    final FakeDatabase db = FakeDatabase();
    Get.put(PreferensiController(PreferenceService(prefs))..muat());
    Get.put(CatatanController(db));
    await tester.binding.setSurfaceSize(const Size(430, 932));
    addTearDown(() => tester.binding.setSurfaceSize(null));
    await tester.pumpWidget(const LocalNoteApp());
    await tester.pumpAndSettle();
    return db;
  }

  tearDown(Get.reset);

  testWidgets('aplikasi dimulai dengan keadaan kosong dan validasi formulir', (
    WidgetTester tester,
  ) async {
    final FakeDatabase db = await siapkan(tester);

    expect(find.text('LocalNote'), findsOneWidget);
    expect(find.text('Halo, Sobat Lokal'), findsOneWidget);
    expect(find.text('Belum ada catatan'), findsOneWidget);
    expect(find.text('0 catatan'), findsOneWidget);

    await tester.tap(find.text('Tulis catatan'));
    await tester.pumpAndSettle();
    expect(find.text('Catatan baru'), findsOneWidget);

    await tester.tap(find.byKey(const Key('simpan-catatan')));
    await tester.pumpAndSettle();
    expect(find.text('Judul catatan wajib diisi.'), findsOneWidget);
    expect(find.text('Isi catatan wajib diisi.'), findsOneWidget);
    expect(db.jumlahTambahDipanggil, 0);
  });

  testWidgets('tambah catatan menyimpan ke database lalu tampil di beranda', (
    WidgetTester tester,
  ) async {
    final FakeDatabase db = await siapkan(tester);
    await tester.tap(find.text('Tulis catatan'));
    await tester.pumpAndSettle();

    await tester.enterText(find.byKey(const Key('judul')), 'Belajar SQLite');
    await tester.enterText(
      find.byKey(const Key('isi')),
      'Membuat tabel catatan lokal dan mengujinya.',
    );
    await tester.tap(find.byKey(const Key('simpan-catatan')));
    await tester.pumpAndSettle();

    expect(db.isi, hasLength(1));
    expect(db.isi.single.judul, 'Belajar SQLite');
    expect(find.text('Belajar SQLite'), findsOneWidget);
    expect(find.text('1 catatan'), findsOneWidget);
    expect(find.textContaining('Catatan baru tersimpan'), findsOneWidget);
  });

  testWidgets('pengaturan tema gelap memakai SharedPreferences dan bereaksi', (
    WidgetTester tester,
  ) async {
    await siapkan(tester);
    await tester.tap(find.byTooltip('Pengaturan'));
    await tester.pumpAndSettle();
    expect(find.text('Pengaturan'), findsOneWidget);
    expect(find.text('Dua lapis penyimpanan lokal'), findsOneWidget);

    await tester.tap(find.byKey(const Key('switch-tema')));
    await tester.pumpAndSettle();

    final SharedPreferences prefs = await SharedPreferences.getInstance();
    expect(Get.find<PreferensiController>().temaGelap.value, isTrue);
    expect(prefs.getBool(PreferenceService.kunciTemaGelap), isTrue);
    expect(
      Theme.of(tester.element(find.text('Pengaturan'))).brightness,
      Brightness.dark,
    );
  });
}
