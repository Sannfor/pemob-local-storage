import 'package:flutter/material.dart';
import 'package:get/get.dart';

import '../controllers/catatan_controller.dart';
import '../models/catatan.dart';
import '../theme/app_theme.dart';

class CatatanFormPage extends StatefulWidget {
  const CatatanFormPage({super.key, this.catatan});

  final Catatan? catatan;

  @override
  State<CatatanFormPage> createState() => _CatatanFormPageState();
}

class _CatatanFormPageState extends State<CatatanFormPage> {
  final GlobalKey<FormState> _formKey = GlobalKey<FormState>();
  late final TextEditingController _judulCtrl;
  late final TextEditingController _isiCtrl;
  late String _kategori;
  bool _menyimpan = false;

  bool get _modeEdit => widget.catatan != null;

  @override
  void initState() {
    super.initState();
    _judulCtrl = TextEditingController(text: widget.catatan?.judul ?? '');
    _isiCtrl = TextEditingController(text: widget.catatan?.isi ?? '');
    _kategori = widget.catatan?.kategori ?? 'Ide';
  }

  @override
  void dispose() {
    _judulCtrl.dispose();
    _isiCtrl.dispose();
    super.dispose();
  }

  Future<void> _simpan() async {
    if (_menyimpan || !_formKey.currentState!.validate()) return;
    setState(() => _menyimpan = true);
    final DateTime sekarang = DateTime.now();
    final Catatan catatan = Catatan(
      id: widget.catatan?.id,
      judul: _judulCtrl.text.trim(),
      isi: _isiCtrl.text.trim(),
      kategori: _kategori,
      dibuat: widget.catatan?.dibuat ?? sekarang,
      diperbarui: sekarang,
    );
    try {
      await Get.find<CatatanController>().simpan(catatan);
      if (mounted) Navigator.of(context).pop(true);
    } catch (error) {
      if (!mounted) return;
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Gagal menyimpan catatan: $error')),
      );
      setState(() => _menyimpan = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    return Scaffold(
      appBar: AppBar(title: Text(_modeEdit ? 'Edit catatan' : 'Catatan baru')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            children: <Widget>[
              Container(
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: AppTheme.ungu.withValues(alpha: 0.09),
                  borderRadius: BorderRadius.circular(18),
                  border: Border.all(
                    color: AppTheme.ungu.withValues(alpha: 0.18),
                  ),
                ),
                child: Row(
                  children: <Widget>[
                    const Icon(Icons.storage_rounded, color: AppTheme.ungu),
                    const SizedBox(width: 11),
                    Expanded(
                      child: Text(
                        'Catatan disimpan di database SQLite perangkat. '
                        'Tidak memerlukan koneksi internet.',
                        style: TextStyle(
                          fontSize: 12,
                          height: 1.45,
                          color: scheme.onSurfaceVariant,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'Judul',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              TextFormField(
                key: const Key('judul'),
                controller: _judulCtrl,
                textCapitalization: TextCapitalization.sentences,
                textInputAction: TextInputAction.next,
                maxLength: 80,
                decoration: const InputDecoration(
                  hintText: 'Contoh: Rencana belajar minggu ini',
                  prefixIcon: Icon(Icons.title_rounded),
                  counterText: '',
                ),
                validator: (String? nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return 'Judul catatan wajib diisi.';
                  }
                  if (nilai.trim().length < 3) {
                    return 'Judul minimal 3 karakter.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 15),
              const Text(
                'Kategori',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              DropdownButtonFormField<String>(
                key: const Key('kategori'),
                initialValue: _kategori,
                decoration: const InputDecoration(
                  prefixIcon: Icon(Icons.sell_outlined),
                ),
                items: Catatan.kategoriTersedia
                    .map(
                      (String nilai) => DropdownMenuItem<String>(
                        value: nilai,
                        child: Text(nilai),
                      ),
                    )
                    .toList(),
                onChanged: (String? nilai) {
                  if (nilai != null) setState(() => _kategori = nilai);
                },
              ),
              const SizedBox(height: 15),
              const Text(
                'Isi catatan',
                style: TextStyle(fontSize: 12.5, fontWeight: FontWeight.w800),
              ),
              const SizedBox(height: 7),
              TextFormField(
                key: const Key('isi'),
                controller: _isiCtrl,
                textCapitalization: TextCapitalization.sentences,
                keyboardType: TextInputType.multiline,
                minLines: 6,
                maxLines: 10,
                decoration: const InputDecoration(
                  hintText:
                      'Tuliskan ide, rencana, atau hal yang ingin diingat...',
                  alignLabelWithHint: true,
                ),
                validator: (String? nilai) {
                  if (nilai == null || nilai.trim().isEmpty) {
                    return 'Isi catatan wajib diisi.';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 23),
              SizedBox(
                height: 52,
                child: FilledButton.icon(
                  key: const Key('simpan-catatan'),
                  onPressed: _menyimpan ? null : _simpan,
                  style: FilledButton.styleFrom(
                    backgroundColor: AppTheme.ungu,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                  icon: _menyimpan
                      ? const SizedBox(
                          width: 18,
                          height: 18,
                          child: CircularProgressIndicator(
                            strokeWidth: 2,
                            color: Colors.white,
                          ),
                        )
                      : const Icon(Icons.save_rounded, size: 20),
                  label: Text(
                    _modeEdit ? 'Simpan Perubahan' : 'Simpan Catatan',
                    style: const TextStyle(
                      fontSize: 14.5,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Icon(
                    Icons.lock_outline_rounded,
                    size: 14,
                    color: scheme.onSurfaceVariant,
                  ),
                  const SizedBox(width: 5),
                  Flexible(
                    child: Text(
                      'Data tetap tersedia tanpa internet.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 11.5,
                        color: scheme.onSurfaceVariant,
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}
