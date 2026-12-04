import 'package:flutter/material.dart';

import 'profile_page.dart';

void main() => runApp(const ProfileFlutterApp());

/// 个人主页的 Flutter 入口，由原生 ProfileFragment 通过缓存引擎挂载。
class ProfileFlutterApp extends StatelessWidget {
  const ProfileFlutterApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: '个人主页',
      debugShowCheckedModeBanner: false,
      theme: _theme(Brightness.light),
      darkTheme: _theme(Brightness.dark),
      home: const ProfilePage(),
    );
  }

  static ThemeData _theme(Brightness brightness) {
    return ThemeData(
      brightness: brightness,
      colorSchemeSeed: Colors.blue,
      useMaterial3: true,
      scaffoldBackgroundColor: brightness == Brightness.light
          ? const Color(0xFFF5F6F8)
          : null,
    );
  }
}
