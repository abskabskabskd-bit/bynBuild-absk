// © عبود - جميع الحقوق محفوظة
import 'package:flutter/material.dart';

import 'screens.dart';

void main() {
  runApp(const RealmeThemesApp());
}

class RealmeThemesApp extends StatelessWidget {
  const RealmeThemesApp({super.key});

  static const _seed = Color(0xFFFFC400);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'ثيمات ريلمي',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: _seed),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      darkTheme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(
          seedColor: _seed,
          brightness: Brightness.dark,
        ),
        appBarTheme: const AppBarTheme(centerTitle: true),
      ),
      themeMode: ThemeMode.system,
      builder: (context, child) => Directionality(
        textDirection: TextDirection.rtl,
        child: child ?? const SizedBox.shrink(),
      ),
      home: const HomePage(),
    );
  }
}
