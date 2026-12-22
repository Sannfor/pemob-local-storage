import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';

import 'controllers/catatan_controller.dart';
import 'controllers/preferensi_controller.dart';
import 'pages/home_page.dart';
import 'services/local_note_database.dart';
import 'services/preference_service.dart';
import 'theme/app_theme.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  final SharedPreferences prefs = await SharedPreferences.getInstance();
  Get.put(PreferensiController(PreferenceService(prefs))..muat());
  Get.put(CatatanController(LocalNoteDatabase.instance));
  runApp(const LocalNoteApp());
}

class LocalNoteApp extends StatelessWidget {
  const LocalNoteApp({super.key});

  @override
  Widget build(BuildContext context) {
    final PreferensiController preferensi = Get.find<PreferensiController>();
    return Obx(
      () => GetMaterialApp(
        title: 'LocalNote',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.terang,
        darkTheme: AppTheme.gelap,
        themeMode: preferensi.temaGelap.value
            ? ThemeMode.dark
            : ThemeMode.light,
        home: const HomePage(),
      ),
    );
  }
}
