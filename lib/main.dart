import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'providers/gpa_provider.dart';
import 'screens/home_screen.dart';
import 'screens/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    const primaryBlue = Color(0xFF1F6FEB);
    const secondaryGreen = Color(0xFF18C29C);

    final lightColorScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.light,
    ).copyWith(
      primary: primaryBlue,
      secondary: secondaryGreen,
      tertiary: const Color(0xFFFFA94D),
      surface: Colors.white,
      error: const Color(0xFFE05252),
      outline: const Color(0xFFD7E0EF),
      surfaceTint: Colors.transparent,
    );

    final darkColorScheme = ColorScheme.fromSeed(
      seedColor: primaryBlue,
      brightness: Brightness.dark,
    ).copyWith(
      primary: primaryBlue,
      secondary: secondaryGreen,
      tertiary: const Color(0xFFFFA94D),
      surface: const Color(0xFF1E1E2E),
      onSurface: const Color(0xFFCDD6F4),
      error: const Color(0xFFE05252),
      outline: const Color(0xFF45475A),
      surfaceTint: Colors.transparent,
    );

    ThemeData buildTheme(ColorScheme colorScheme, Brightness brightness) {
      final baseTheme = ThemeData(
        useMaterial3: true,
        brightness: brightness,
        colorScheme: colorScheme,
      );

      final isDark = brightness == Brightness.dark;
      final textColor = isDark ? const Color(0xFFCDD6F4) : const Color(0xFF14213D);
      final subTextColor = isDark ? const Color(0xFF9399B2) : const Color(0xFF5B6578);

      return baseTheme.copyWith(
        scaffoldBackgroundColor: isDark ? const Color(0xFF181825) : const Color(0xFFF4F7FB),
        appBarTheme: const AppBarTheme(
          backgroundColor: Colors.transparent,
          elevation: 0,
          scrolledUnderElevation: 0,
        ),
        textTheme: baseTheme.textTheme.copyWith(
          displaySmall: TextStyle(
            fontSize: 40,
            fontWeight: FontWeight.w800,
            color: textColor,
            height: 0.95,
          ),
          headlineSmall: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
          titleLarge: TextStyle(
            fontSize: 22,
            fontWeight: FontWeight.w700,
            color: textColor,
          ),
          titleMedium: TextStyle(
            fontSize: 16,
            fontWeight: FontWeight.w700,
            color: isDark ? const Color(0xFFBAC2DE) : const Color(0xFF1F2A44),
          ),
          bodyLarge: TextStyle(
            fontSize: 16,
            color: isDark ? const Color(0xFFCDD6F4) : const Color(0xFF33415C),
            height: 1.45,
          ),
          bodyMedium: TextStyle(
            fontSize: 14,
            color: subTextColor,
            height: 1.45,
          ),
          labelLarge: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w700,
          ),
        ),
        cardTheme: CardThemeData(
          color: colorScheme.surface,
          elevation: 0,
          margin: EdgeInsets.zero,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(28),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: isDark ? const Color(0xFF313244) : Colors.white,
          contentPadding: const EdgeInsets.symmetric(
            horizontal: 18,
            vertical: 18,
          ),
          labelStyle: TextStyle(color: subTextColor),
          hintStyle: const TextStyle(color: Color(0xFF94A3B8)),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.outline),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.outline),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: BorderSide(color: colorScheme.primary, width: 1.6),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(color: Color(0xFFE05252)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(18),
            borderSide: const BorderSide(
              color: Color(0xFFE05252),
              width: 1.6,
            ),
          ),
        ),
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: colorScheme.primary,
            foregroundColor: Colors.white,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        outlinedButtonTheme: OutlinedButtonThemeData(
          style: OutlinedButton.styleFrom(
            foregroundColor: colorScheme.primary,
            padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 16),
            side: BorderSide(color: colorScheme.outline),
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(18),
            ),
          ),
        ),
        floatingActionButtonTheme: FloatingActionButtonThemeData(
          backgroundColor: colorScheme.primary,
          foregroundColor: Colors.white,
          elevation: 8,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
        ),
        dividerColor: isDark ? const Color(0xFF45475A) : const Color(0xFFE6EDF7),
      );
    }

    return ChangeNotifierProvider(
      create: (_) => GpaProvider(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'GPA Calculator',
        theme: buildTheme(lightColorScheme, Brightness.light),
        darkTheme: buildTheme(darkColorScheme, Brightness.dark),
        themeMode: ThemeMode.system,
      home: const _AppShell(),
      ),
    );
  }
}

class _AppShell extends StatefulWidget {
  const _AppShell();

  @override
  State<_AppShell> createState() => _AppShellState();
}

class _AppShellState extends State<_AppShell> {
  bool _showSplash = true;

  @override
  void initState() {
    super.initState();
    Future<void>.delayed(const Duration(milliseconds: 4200), () {
      if (!mounted) {
        return;
      }

      setState(() {
        _showSplash = false;
      });
    });
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedSwitcher(
      duration: const Duration(milliseconds: 600),
      switchInCurve: Curves.easeOutCubic,
      switchOutCurve: Curves.easeInCubic,
      transitionBuilder: (child, animation) {
        return FadeTransition(opacity: animation, child: child);
      },
      child: _showSplash
          ? const SplashScreen(key: ValueKey('splash-screen'))
          : const HomeScreen(key: ValueKey('home-screen')),
    );
  }
}
