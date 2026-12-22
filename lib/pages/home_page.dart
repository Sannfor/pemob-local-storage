import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/catatan_controller.dart';
import '../controllers/preferensi_controller.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';
import '../widgets/catatan_card.dart';
import 'catatan_form_page.dart';
import 'pengaturan_page.dart';

class HomePage extends StatelessWidget {
  const HomePage({super.key});

  @override
  Widget build(BuildContext context) {
    final CatatanController catatan = Get.find<CatatanController>();
    final PreferensiController preferensi = Get.find<PreferensiController>();
    final ColorScheme scheme = Theme.of(context).colorScheme;

    return Scaffold(
      appBar: AppBar(
        title: const Row(
          children: <Widget>[
            Icon(Icons.auto_stories_rounded, color: AppTheme.ungu, size: 26),
            SizedBox(width: 8),
            Text('LocalNote'),
          ],
        ),
        actions: <Widget>[
          IconButton(
            tooltip: 'Pengaturan',
            onPressed: () => Get.to<void>(() => const PengaturanPage()),
            icon: const Icon(Icons.tune_rounded),
          ),
          const SizedBox(width: 6),
        ],
      ),
      body: Obx(() {
        final bool pertamaKaliMemuat =
            catatan.sedangMemuat.value && catatan.daftar.isEmpty;
        if (pertamaKaliMemuat) {
          return const Center(child: CircularProgressIndicator());
        }
        if (catatan.pesanGalat.value != null && catatan.daftar.isEmpty) {
          return _GalatLokal(
            pesan: catatan.pesanGalat.value!,
            onCoba: catatan.muat,
          );
        }
        final List<Catatan> tampil = catatan.tampil;
        return RefreshIndicator(
          color: AppTheme.ungu,
          onRefresh: catatan.muat,
          child: ListView(
            physics: const AlwaysScrollableScrollPhysics(),
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 110),
            children: <Widget>[
              _KartuSapaan(
                nama: preferensi.namaPanggilan.value,
                jumlah: catatan.daftar.length,
              ),
              const SizedBox(height: 18),
              TextField(
                onChanged: catatan.ubahKueri,
                textInputAction: TextInputAction.search,
                decoration: InputDecoration(
                  hintText: 'Cari judul atau isi catatan...',
                  hintStyle: TextStyle(color: scheme.onSurfaceVariant),
                  prefixIcon: const Icon(Icons.search_rounded),
                ),
              ),
              const SizedBox(height: 14),
              SizedBox(
                height: 36,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: CatatanController.filterKategori.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 8),
                  itemBuilder: (BuildContext context, int index) {
                    final String kategori =
                        CatatanController.filterKategori[index];
                    final bool aktif = catatan.kategoriAktif.value == kategori;
                    return ChoiceChip(
                      label: Text(kategori),
                      selected: aktif,
                      showCheckmark: false,
                      onSelected: (_) => catatan.ubahKategori(kategori),
                      selectedColor: AppTheme.ungu,
                      backgroundColor: scheme.surface,
                      side: BorderSide(color: scheme.outlineVariant),
                      labelStyle: TextStyle(
                        color: aktif ? Colors.white : scheme.onSurfaceVariant,
                        fontSize: 12,
                        fontWeight: FontWeight.w700,
                      ),
                      visualDensity: VisualDensity.compact,
                    );
                  },
                ),
              ),
              const SizedBox(height: 19),
              Row(
                children: <Widget>[
                  const Text(
                    'Catatan terbaru',
                    style: TextStyle(fontSize: 17, fontWeight: FontWeight.w800),
                  ),
                  const Spacer(),
                  Text(
                    '${tampil.length} catatan',
                    style: TextStyle(
                      fontSize: 12,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 11),
              if (tampil.isEmpty)
                _CatatanKosong(
                  sedangMencari:
                      catatan.kueri.value.trim().isNotEmpty ||
                      catatan.kategoriAktif.value != 'Semua',
                  onTulis: () => _bukaForm(context),
                )
              else
                for (final Catatan item in tampil)
                  CatatanCard(
                    key: ValueKey<String>('catatan-${item.id}'),
                    catatan: item,
                    tampilkanPratinjau: preferensi.tampilkanPratinjau.value,
                    onTap: () => _bukaForm(context, item),
                    onUbah: () => _bukaForm(context, item),
                    onHapus: () => _konfirmasiHapus(context, item, catatan),
                  ),
            ],
          ),
        );
      }),
      floatingActionButton: FloatingActionButton.extended(
        heroTag: 'tambah-catatan',
        onPressed: () => _bukaForm(context),
        backgroundColor: AppTheme.ungu,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.edit_note_rounded),
        label: const Text(
          'Tulis catatan',
          style: TextStyle(fontWeight: FontWeight.w800),
        ),
      ),
    );
  }

  Future<void> _bukaForm(BuildContext context, [Catatan? item]) async {
    final bool? berhasil = await Get.to<bool>(
      () => CatatanFormPage(catatan: item),
    );
    if (berhasil == true && context.mounted) {
      final String pesan = item == null
          ? 'Catatan baru tersimpan di perangkat.'
          : 'Perubahan catatan tersimpan di perangkat.';
      ScaffoldMessenger.of(context)
        ..hideCurrentSnackBar()
        ..showSnackBar(SnackBar(content: Text(pesan)));
    }
  }

  Future<void> _konfirmasiHapus(
    BuildContext context,
    Catatan item,
    CatatanController controller,
  ) async {
    final bool? ya = await showDialog<bool>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          icon: const Icon(
            Icons.delete_forever_rounded,
            color: Color(0xFFDC2626),
            size: 32,
          ),
          title: const Text('Hapus catatan?'),
          content: Text(
            'Catatan "${item.judul}" akan dihapus permanen dari penyimpanan lokal.',
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Batal'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: const Color(0xFFDC2626),
                foregroundColor: Colors.white,
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Hapus'),
            ),
          ],
        );
      },
    );
    if (ya != true) return;
    try {
      final int? id = item.id;
      if (id == null) return;
      await controller.hapus(id);
      if (context.mounted) {
        ScaffoldMessenger.of(context)
          ..hideCurrentSnackBar()
          ..showSnackBar(const SnackBar(content: Text('Catatan dihapus.')));
      }
    } catch (error) {
      if (context.mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('Gagal menghapus catatan: $error')),
        );
      }
    }
  }
}

class _KartuSapaan extends StatelessWidget {
  const _KartuSapaan({required this.nama, required this.jumlah});

  final String nama;
  final int jumlah;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.fromLTRB(21, 21, 18, 20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: <Color>[Color(0xFF4338CA), Color(0xFF7C3AED)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(26),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x334338CA),
            blurRadius: 22,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.16),
              borderRadius: BorderRadius.circular(30),
            ),
            child: const Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(Icons.offline_pin_rounded, color: Colors.white, size: 15),
                SizedBox(width: 5),
                Text(
                  'OFFLINE · TERSIMPAN DI PERANGKAT',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 9.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 0.45,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 16),
          Text(
            'Halo, $nama',
            style: const TextStyle(
              color: Colors.white,
              fontSize: 24,
              fontWeight: FontWeight.w800,
              height: 1.15,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            jumlah == 0
                ? 'Mulai tulis catatan pertamamu. Semua tersimpan lokal.'
                : '$jumlah catatan tersimpan aman di perangkat ini.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.84),
              fontSize: 12.5,
              height: 1.45,
            ),
          ),
        ],
      ),
    );
  }
}

class _CatatanKosong extends StatelessWidget {
  const _CatatanKosong({required this.sedangMencari, required this.onTulis});

  final bool sedangMencari;
  final VoidCallback onTulis;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 34),
      decoration: BoxDecoration(
        color: scheme.surface,
        borderRadius: BorderRadius.circular(24),
        border: Border.all(color: scheme.outlineVariant),
      ),
      child: Column(
        children: <Widget>[
          Container(
            width: 72,
            height: 72,
            decoration: const BoxDecoration(
              color: AppTheme.lavender,
              shape: BoxShape.circle,
            ),
            child: Icon(
              sedangMencari
                  ? Icons.search_off_rounded
                  : Icons.edit_note_rounded,
              size: 36,
              color: AppTheme.ungu,
            ),
          ),
          const SizedBox(height: 15),
          Text(
            sedangMencari ? 'Catatan tidak ditemukan' : 'Belum ada catatan',
            style: const TextStyle(fontSize: 16, fontWeight: FontWeight.w800),
          ),
          const SizedBox(height: 5),
          Text(
            sedangMencari
                ? 'Coba kata kunci atau kategori lain.'
                : 'Tekan Tulis catatan untuk menyimpan ide pertamamu.',
            textAlign: TextAlign.center,
            style: TextStyle(fontSize: 12.5, color: scheme.onSurfaceVariant),
          ),
          if (!sedangMencari) ...<Widget>[
            const SizedBox(height: 16),
            OutlinedButton.icon(
              onPressed: onTulis,
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('Mulai menulis'),
            ),
          ],
        ],
      ),
    );
  }
}

class _GalatLokal extends StatelessWidget {
  const _GalatLokal({required this.pesan, required this.onCoba});

  final String pesan;
  final Future<void> Function() onCoba;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(28),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            const Icon(Icons.storage_rounded, size: 48, color: AppTheme.ungu),
            const SizedBox(height: 12),
            const Text(
              'Penyimpanan lokal belum dapat dibaca',
              textAlign: TextAlign.center,
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 16),
            ),
            const SizedBox(height: 6),
            Text(pesan, textAlign: TextAlign.center),
            const SizedBox(height: 16),
            FilledButton(onPressed: onCoba, child: const Text('Coba lagi')),
          ],
        ),
      ),
    );
  }
}
