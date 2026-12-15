import 'package:flutter/material.dart';
import 'screens/contact_list_screen.dart';

class AppColors {
  static const background = Color(0xFFF8F9FC);
  static const lavender = Color(0xFF8B78E6);
  static const lavenderSoft = Color(0xFFF3EFFE);
  static const lavenderDark = Color(0xFF604DB8);
  static const yellow = Color(0xFFFDE68A);
  static const yellowText = Color(0xFF374151);
  static const textTitle = Color(0xFF1F2937);
  static const textSub = Color(0xFF6B7280);
  static const border = Color(0xFFE5E1F1);
}

void main() => runApp(const MyApp());

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final scheme = ColorScheme.fromSeed(
      seedColor: AppColors.lavender,
      brightness: Brightness.light,
    ).copyWith(
      primary: AppColors.lavender,
      onPrimary: Colors.white,
      primaryContainer: AppColors.lavenderSoft,
      secondary: AppColors.yellow,
      onSecondary: AppColors.yellowText,
      surface: Colors.white,
    );

    return MaterialApp(
      title: 'Scan Kartu Nama',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        useMaterial3: true,
        colorScheme: scheme,
        scaffoldBackgroundColor: AppColors.background,
        filledButtonTheme: FilledButtonThemeData(
          style: FilledButton.styleFrom(
            backgroundColor: AppColors.lavender,
            foregroundColor: Colors.white,
            minimumSize: const Size.fromHeight(52),
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(14)),
            textStyle:
                const TextStyle(fontWeight: FontWeight.w700, fontSize: 15),
          ),
        ),
        inputDecorationTheme: InputDecorationTheme(
          filled: true,
          fillColor: Colors.white,
          contentPadding:
              const EdgeInsets.symmetric(horizontal: 14, vertical: 14),
          hintStyle: const TextStyle(color: AppColors.textSub, fontSize: 14),
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          enabledBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: AppColors.border),
          ),
          focusedBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: AppColors.lavender, width: 1.6),
          ),
          errorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide: const BorderSide(color: Color(0xFFBA1A1A)),
          ),
          focusedErrorBorder: OutlineInputBorder(
            borderRadius: BorderRadius.circular(12),
            borderSide:
                const BorderSide(color: Color(0xFFBA1A1A), width: 1.6),
          ),
        ),
      ),
      home: const ContactListScreen(),
    );
  }
}