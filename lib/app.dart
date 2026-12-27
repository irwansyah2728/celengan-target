import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/intro/intro_page.dart';
import 'features/security/kunci.dart';

class CelenganApp extends StatelessWidget {
  const CelenganApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Celengan Target Ultimate',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        builder: (_, child) => Gerbang(child: child!),
        home: const IntroPage(),
      );
}
