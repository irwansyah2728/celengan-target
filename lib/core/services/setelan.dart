import 'package:shared_preferences/shared_preferences.dart';

class Setelan {
  static bool suara = true, getar = true, efek = true, sembunyi = false;

  static Future<void> muat() async {
    final p = await SharedPreferences.getInstance();
    suara = p.getBool('suara') ?? true;
    getar = p.getBool('getar') ?? true;
    efek = p.getBool('efek') ?? true;
    sembunyi = p.getBool('sembunyi') ?? false;
  }

  static Future<void> simpan(String kunci, bool nilai) async {
    final p = await SharedPreferences.getInstance();
    await p.setBool(kunci, nilai);
    await muat();
  }
}
