import 'package:flutter/material.dart';
import 'screens/home_shell.dart';
import 'services/preferences_service.dart';

class KtWalletApp extends StatefulWidget {
  const KtWalletApp({super.key});
  @override
  State<KtWalletApp> createState() => _KtWalletAppState();
}

class _KtWalletAppState extends State<KtWalletApp> {
  ThemeMode _mode = ThemeMode.system;

  @override
  void initState() {
    super.initState();
    PreferencesService.loadTheme().then((v) {
      if (mounted) setState(() => _mode = v);
    });
  }

  void setTheme(ThemeMode mode) {
    setState(() => _mode = mode);
    PreferencesService.saveTheme(mode);
  }

  ThemeData theme(Brightness brightness) {
    final scheme = ColorScheme.fromSeed(
      seedColor: const Color(0xFF426BDB),
      brightness: brightness,
      surface: brightness == Brightness.light ? const Color(0xFFF7F8FC) : const Color(0xFF111522),
    );
    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: scheme.surface,
      appBarTheme: const AppBarTheme(centerTitle: false, elevation: 0),
      cardTheme: CardThemeData(
        elevation: 0,
        color: brightness == Brightness.light ? Colors.white : const Color(0xFF1B2232),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(22)),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: brightness == Brightness.light ? const Color(0xFFF0F2F8) : const Color(0xFF252D40),
        border: OutlineInputBorder(borderRadius: BorderRadius.circular(15), borderSide: BorderSide.none),
      ),
    );
  }

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'KT -Wallet',
    debugShowCheckedModeBanner: false,
    theme: theme(Brightness.light),
    darkTheme: theme(Brightness.dark),
    themeMode: _mode,
    home: HomeShell(themeMode: _mode, onThemeChanged: setTheme),
  );
}
