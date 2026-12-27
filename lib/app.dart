import 'package:flutter/material.dart';
import 'core/theme/warna.dart';
import 'features/intro/intro_page.dart';
import 'features/security/kunci.dart';

class CelenganApp extends StatelessWidget {
  const CelenganApp({super.key});
  @override
  Widget build(BuildContext context) => ValueListenableBuilder<int>(
        valueListenable: warnaTema,
        builder: (_, warna, __) => MaterialApp(
        title: 'Celengan Target Ultimate',
        debugShowCheckedModeBanner: false,
        theme: temaWarna(warna),
        builder: (_, child) => Gerbang(child: child!),
        home: const IntroPage(),
      ));
}
