import 'package:flutter/material.dart';

import 'pages/home_shell.dart';
import 'services/wishlist_store.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await wishlistController.load(); // muat data lokal sebelum UI tampil
  runApp(const AtlasMimpiApp());
}

class AtlasMimpiApp extends StatelessWidget {
  const AtlasMimpiApp({super.key});

  @override
  Widget build(BuildContext context) {
    const seed = Color(0xFF0B7A75);
    return MaterialApp(
      title: 'Atlas Mimpi',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: ColorScheme.fromSeed(seedColor: seed),
        scaffoldBackgroundColor: const Color(0xFFF6F4EE),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFFF6F4EE),
          surfaceTintColor: Colors.transparent,
          centerTitle: false,
          titleTextStyle: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: Color(0xFF12332F),
          ),
        ),
        cardTheme: CardThemeData(
          color: Colors.white,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(16),
            side: const BorderSide(color: Color(0xFFE5E1D6)),
          ),
        ),
      ),
      home: const HomeShell(),
    );
  }
}
