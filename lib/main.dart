import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/services/setelan.dart';
import 'core/theme/warna.dart';
import 'shared/widgets/tengkorak.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Setelan.muat();
  warnaTema.value = (await SharedPreferences.getInstance()).getInt('warna') ?? 0;
  avatar.value = (await SharedPreferences.getInstance()).getString('avatar');
  runApp(const CelenganApp());
}
