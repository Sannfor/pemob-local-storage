import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/preferensi_controller.dart';
import '../theme/app_theme.dart';

class PengaturanPage extends StatefulWidget {
  const PengaturanPage({super.key});

  @override
  State<PengaturanPage> createState() => _PengaturanPageState();
}

class _PengaturanPageState extends State<PengaturanPage> {
  late final TextEditingController _namaCtrl;
  bool _menyimpanNama = false;

  @override
  void initState() {
    super.initState();
    _namaCtrl = TextEditingController(
      text: Get.find<PreferensiController>().namaPanggilan.value,
    );
  }

  @override
  void dispose() {
    _namaCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpanNama() async {
    if (_menyimpanNama) return;
    setState(() => _menyimpanNama = true);
    await Get.find<PreferensiController>().ubahNama(_namaCtrl.text);
    if (!mounted) return;
    FocusScope.of(context).unfocus();
    setState(() => _menyimpanNama = false);
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        const SnackBar(content: Text('Nama panggilan tersimpan di perangkat.')),
      );
  }

  @override
  Widget build(BuildContext context) {
    final PreferensiController controller = Get.find<PreferensiController>();
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: const Text('Pengaturan')),
      body: Obx(
        () => ListView(
          padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
          children: <Widget>[
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: <Color>[
                    AppTheme.ungu,
                    controller.temaGelap.value
                        ? const Color(0xFF9333EA)
                        : const Color(0xFF7C3AED),
                  ],
                ),
                borderRadius: BorderRadius.circular(22),
              ),
              child: Row(
                children: <Widget>[
                  Container(
                    width: 46,
                    height: 46,
                    decoration: BoxDecoration(
                      color: Colors.white.withValues(alpha: 0.18),
                      borderRadius: BorderRadius.circular(14),
                    ),
                    child: const Icon(
                      Icons.tune_rounded,
                      color: Colors.white,
                      size: 25,
                    ),
                  ),
                  const SizedBox(width: 13),
                  const Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'Preferensi lokal',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 17,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        SizedBox(height: 3),
                        Text(
                          'Disimpan ringan dengan SharedPreferences.',
                          style: TextStyle(
                            color: Colors.white70,
                            fontSize: 11.5,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            const _LabelBagian(
              ikon: Icons.badge_outlined,
              judul: 'Profil lokal',
            ),
            const SizedBox(height: 9),
            TextField(
              key: const Key('nama-panggilan'),
              controller: _namaCtrl,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _simpanNama(),
              decoration: const InputDecoration(
                labelText: 'Nama panggilan',
                hintText: 'Sobat Lokal',
                prefixIcon: Icon(Icons.person_outline_rounded),
              ),
            ),
            const SizedBox(height: 10),
            Align(
              alignment: Alignment.centerRight,
              child: FilledButton.icon(
                key: const Key('simpan-nama'),
                onPressed: _menyimpanNama ? null : _simpanNama,
                icon: const Icon(Icons.save_outlined, size: 18),
                label: const Text('Simpan nama'),
              ),
            ),
            const SizedBox(height: 19),
            const _LabelBagian(ikon: Icons.palette_outlined, judul: 'Tampilan'),
            const SizedBox(height: 9),
            Material(
              color: scheme.surface,
              clipBehavior: Clip.antiAlias,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(22),
                side: BorderSide(color: scheme.outlineVariant),
              ),
              child: Column(
                children: <Widget>[
                  SwitchListTile(
                    key: const Key('switch-tema'),
                    secondary: const Icon(Icons.dark_mode_outlined),
                    title: const Text(
                      'Tema gelap',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Ubah warna antarmuka dan simpan pilihannya.',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    value: controller.temaGelap.value,
                    onChanged: controller.aturTemaGelap,
                  ),
                  Divider(height: 1, color: scheme.outlineVariant),
                  SwitchListTile(
                    key: const Key('switch-pratinjau'),
                    secondary: const Icon(Icons.notes_rounded),
                    title: const Text(
                      'Pratinjau isi catatan',
                      style: TextStyle(fontWeight: FontWeight.w700),
                    ),
                    subtitle: const Text(
                      'Tampilkan cuplikan isi pada kartu daftar.',
                      style: TextStyle(fontSize: 11.5),
                    ),
                    value: controller.tampilkanPratinjau.value,
                    onChanged: controller.aturPratinjau,
                  ),
                ],
              ),
            ),
            const SizedBox(height: 22),
            Container(
              padding: const EdgeInsets.all(17),
              decoration: BoxDecoration(
                color: scheme.surface,
                borderRadius: BorderRadius.circular(22),
                border: Border.all(color: scheme.outlineVariant),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: <Widget>[
                  const Row(
                    children: <Widget>[
                      Icon(
                        Icons.shield_outlined,
                        size: 19,
                        color: AppTheme.ungu,
                      ),
                      SizedBox(width: 7),
                      Expanded(
                        child: Text(
                          'Dua lapis penyimpanan lokal',
                          style: TextStyle(
                            fontSize: 13.5,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 12),
                  _BarisPenyimpanan(
                    judul: 'SQLite · localnote.db',
                    isi: 'Judul, isi, kategori, dan waktu catatan.',
                  ),
                  const SizedBox(height: 10),
                  _BarisPenyimpanan(
                    judul: 'SharedPreferences',
                    isi: 'Nama panggilan, tema gelap, dan opsi pratinjau.',
                  ),
                  const SizedBox(height: 12),
                  Text(
                    'Tidak ada data yang dikirim ke server. Semua tetap tersedia '
                    'ketika aplikasi dibuka kembali tanpa internet.',
                    style: TextStyle(
                      fontSize: 11.5,
                      height: 1.5,
                      color: scheme.onSurfaceVariant,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _LabelBagian extends StatelessWidget {
  const _LabelBagian({required this.ikon, required this.judul});

  final IconData ikon;
  final String judul;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: <Widget>[
        Icon(ikon, size: 17, color: AppTheme.ungu),
        const SizedBox(width: 7),
        Text(
          judul,
          style: const TextStyle(fontSize: 14.5, fontWeight: FontWeight.w800),
        ),
      ],
    );
  }
}

class _BarisPenyimpanan extends StatelessWidget {
  const _BarisPenyimpanan({required this.judul, required this.isi});

  final String judul;
  final String isi;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: <Widget>[
        Container(
          margin: const EdgeInsets.only(top: 5),
          width: 6,
          height: 6,
          decoration: const BoxDecoration(
            color: AppTheme.ungu,
            shape: BoxShape.circle,
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Text(
                judul,
                style: const TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 1),
              Text(
                isi,
                style: TextStyle(
                  fontSize: 11.2,
                  color: scheme.onSurfaceVariant,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
