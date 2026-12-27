import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'app.dart';
import 'core/services/setelan.dart';
import 'shared/widgets/tengkorak.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Setelan.muat();
  avatar.value = (await SharedPreferences.getInstance()).getString('avatar');
  runApp(const CelenganApp());
}
