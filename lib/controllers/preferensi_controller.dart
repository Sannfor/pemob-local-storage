import 'package:get/get.dart';

import '../services/preference_service.dart';

class PreferensiController extends GetxController {
  PreferensiController(this._service);

  final PreferenceService _service;

  final RxString namaPanggilan = PreferenceService.namaBawaan.obs;
  final RxBool temaGelap = false.obs;
  final RxBool tampilkanPratinjau = true.obs;

  void muat() {
    namaPanggilan.value = _service.namaPanggilan;
    temaGelap.value = _service.temaGelap;
    tampilkanPratinjau.value = _service.tampilkanPratinjau;
  }

  Future<void> ubahNama(String nilai) async {
    await _service.simpanNamaPanggilan(nilai);
    namaPanggilan.value = _service.namaPanggilan;
  }

  Future<void> aturTemaGelap(bool nilai) async {
    temaGelap.value = nilai;
    await _service.simpanTemaGelap(nilai);
  }

  Future<void> aturPratinjau(bool nilai) async {
    tampilkanPratinjau.value = nilai;
    await _service.simpanPratinjau(nilai);
  }
}
