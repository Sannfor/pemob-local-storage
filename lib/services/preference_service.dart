import 'package:shared_preferences/shared_preferences.dart';

/// Penyimpanan key-value ringan untuk preferensi pengguna.
class PreferenceService {
  PreferenceService(this._prefs);

  static const String kunciNama = 'nama_panggilan';
  static const String kunciTemaGelap = 'tema_gelap';
  static const String kunciPratinjau = 'tampilkan_pratinjau';
  static const String namaBawaan = 'Sobat Lokal';

  final SharedPreferences _prefs;

  String get namaPanggilan =>
      _prefs.getString(kunciNama)?.trim().isNotEmpty == true
      ? _prefs.getString(kunciNama)!.trim()
      : namaBawaan;

  bool get temaGelap => _prefs.getBool(kunciTemaGelap) ?? false;

  bool get tampilkanPratinjau => _prefs.getBool(kunciPratinjau) ?? true;

  Future<bool> simpanNamaPanggilan(String nilai) {
    final String bersih = nilai.trim();
    return _prefs.setString(kunciNama, bersih.isEmpty ? namaBawaan : bersih);
  }

  Future<bool> simpanTemaGelap(bool nilai) {
    return _prefs.setBool(kunciTemaGelap, nilai);
  }

  Future<bool> simpanPratinjau(bool nilai) {
    return _prefs.setBool(kunciPratinjau, nilai);
  }
}
