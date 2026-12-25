import 'package:flutter/material.dart';
import 'core/theme/app_theme.dart';
import 'features/dashboard/dashboard_page.dart';

class CelenganApp extends StatelessWidget {
  const CelenganApp({super.key});
  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'Celengan Target Ultimate',
        debugShowCheckedModeBanner: false,
        theme: appTheme,
        home: const DashboardPage(),
      );
}
