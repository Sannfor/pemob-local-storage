import 'package:flutter_test/flutter_test.dart';
import 'package:local_storage/controllers/preferensi_controller.dart';
import 'package:local_storage/services/preference_service.dart';
import 'package:shared_preferences/shared_preferences.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  test(
    'preferensi bawaan dan perubahan tersimpan di SharedPreferences',
    () async {
      SharedPreferences.setMockInitialValues(<String, Object>{});
      final SharedPreferences prefs = await SharedPreferences.getInstance();
      final PreferensiController controller = PreferensiController(
        PreferenceService(prefs),
      )..muat();

      expect(controller.namaPanggilan.value, 'Sobat Lokal');
      expect(controller.temaGelap.value, isFalse);
      expect(controller.tampilkanPratinjau.value, isTrue);

      await controller.ubahNama('Ahmadi');
      await controller.aturTemaGelap(true);
      await controller.aturPratinjau(false);

      final PreferensiController setelahDibukaUlang = PreferensiController(
        PreferenceService(await SharedPreferences.getInstance()),
      )..muat();
      expect(setelahDibukaUlang.namaPanggilan.value, 'Ahmadi');
      expect(setelahDibukaUlang.temaGelap.value, isTrue);
      expect(setelahDibukaUlang.tampilkanPratinjau.value, isFalse);

      await setelahDibukaUlang.ubahNama('   ');
      expect(setelahDibukaUlang.namaPanggilan.value, 'Sobat Lokal');
    },
  );
}
