import 'package:flutter/material.dart';
import 'app.dart';
import 'core/services/setelan.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Setelan.muat();
  runApp(const CelenganApp());
}
