import 'package:flutter/material.dart';

import '../models/catatan.dart';
import '../utils/format_catatan.dart';

class GayaKategori {
  const GayaKategori(this.ikon, this.warna);

  final IconData ikon;
  final Color warna;

  static GayaKategori untuk(String kategori) {
    switch (kategori) {
      case 'Tugas':
        return const GayaKategori(Icons.checklist_rounded, Color(0xFF0284C7));
      case 'Belajar':
        return const GayaKategori(Icons.menu_book_rounded, Color(0xFF059669));
      case 'Ide':
        return const GayaKategori(
          Icons.lightbulb_outline_rounded,
          Color(0xFFD97706),
        );
      default:
        return const GayaKategori(
          Icons.person_outline_rounded,
          Color(0xFF7C3AED),
        );
    }
  }
}

class CatatanCard extends StatelessWidget {
  const CatatanCard({
    super.key,
    required this.catatan,
    required this.tampilkanPratinjau,
    required this.onTap,
    required this.onUbah,
    required this.onHapus,
  });

  final Catatan catatan;
  final bool tampilkanPratinjau;
  final VoidCallback onTap;
  final VoidCallback onUbah;
  final VoidCallback onHapus;

  @override
  Widget build(BuildContext context) {
    final ColorScheme scheme = Theme.of(context).colorScheme;
    final GayaKategori gaya = GayaKategori.untuk(catatan.kategori);
    return Card(
      elevation: 0,
      margin: const EdgeInsets.only(bottom: 12),
      color: scheme.surface,
      surfaceTintColor: Colors.transparent,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(22),
        side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.7)),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(16, 16, 8, 16),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: gaya.warna.withValues(alpha: 0.14),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(gaya.ikon, color: gaya.warna, size: 25),
              ),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: <Widget>[
                    Text(
                      catatan.judul,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w800,
                        height: 1.25,
                      ),
                    ),
                    if (tampilkanPratinjau) ...<Widget>[
                      const SizedBox(height: 6),
                      Text(
                        catatan.isi.replaceAll('\n', ' '),
                        maxLines: 2,
                        overflow: TextOverflow.ellipsis,
                        style: TextStyle(
                          fontSize: 12.5,
                          height: 1.45,
                          color: scheme.onSurfaceVariant,
                        ),
                      ),
                    ],
                    const SizedBox(height: 11),
                    Wrap(
                      spacing: 8,
                      runSpacing: 4,
                      crossAxisAlignment: WrapCrossAlignment.center,
                      children: <Widget>[
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 9,
                            vertical: 4,
                          ),
                          decoration: BoxDecoration(
                            color: gaya.warna.withValues(alpha: 0.13),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Text(
                            catatan.kategori,
                            style: TextStyle(
                              color: gaya.warna,
                              fontSize: 10.5,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                        Text(
                          formatTanggal(catatan.diperbarui),
                          style: TextStyle(
                            fontSize: 10.5,
                            color: scheme.onSurfaceVariant,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              PopupMenuButton<String>(
                tooltip: 'Opsi catatan ${catatan.judul}',
                padding: EdgeInsets.zero,
                icon: Icon(
                  Icons.more_vert_rounded,
                  color: scheme.onSurfaceVariant,
                ),
                onSelected: (String aksi) {
                  if (aksi == 'ubah') onUbah();
                  if (aksi == 'hapus') onHapus();
                },
                itemBuilder: (_) => const <PopupMenuEntry<String>>[
                  PopupMenuItem<String>(
                    value: 'ubah',
                    child: Row(
                      children: <Widget>[
                        Icon(Icons.edit_outlined, size: 19),
                        SizedBox(width: 10),
                        Text('Edit catatan'),
                      ],
                    ),
                  ),
                  PopupMenuItem<String>(
                    value: 'hapus',
                    child: Row(
                      children: <Widget>[
                        Icon(
                          Icons.delete_outline_rounded,
                          size: 19,
                          color: Color(0xFFDC2626),
                        ),
                        SizedBox(width: 10),
                        Text(
                          'Hapus catatan',
                          style: TextStyle(color: Color(0xFFDC2626)),
                        ),
                      ],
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
