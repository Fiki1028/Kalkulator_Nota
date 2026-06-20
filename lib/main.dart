// lib/main.dart

import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'di/injection_container.dart' as di;
import 'di/injection_container.dart';
import 'features/nota_calculator/presentation/bloc/nota_bloc.dart';
import 'features/nota_calculator/presentation/screens/input_nota_screen.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Inisialisasi format tanggal Bahasa Indonesia
  await initializeDateFormatting('id_ID', null);

  // Inisialisasi semua dependency (termasuk database)
  await di.initDependencies();

  runApp(const KalkulatorNotaApp());
}

class KalkulatorNotaApp extends StatelessWidget {
  const KalkulatorNotaApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider<NotaBloc>(
          create: (_) => sl<NotaBloc>()..add(const NotaMuatSemuaEvent()),
        ),
      ],
      child: MaterialApp(
        title: 'Kalkulator Nota',
        debugShowCheckedModeBanner: false,
        theme: _buildTheme(),
        home: const InputNotaScreen(),
      ),
    );
  }

  ThemeData _buildTheme() {
    const Color deepNavy = Color(0xFF0D1B2A);
    const Color navyAccent = Color(0xFF1B2A3E);
    const Color accentBlue = Color(0xFF4A90E2);
    const Color accentCyan = Color(0xFF00C8C8);
    const Color surfaceColor = Color(0xFF162032);
    const Color onSurface = Color(0xFFE8EDF2);
    const Color subtleText = Color(0xFF8A9BB0);

    return ThemeData(
      useMaterial3: true,
      brightness: Brightness.dark,
      scaffoldBackgroundColor: deepNavy,
      colorScheme: const ColorScheme.dark(
        primary: accentBlue,
        secondary: accentCyan,
        surface: surfaceColor,
        onSurface: onSurface,
        onPrimary: Colors.white,
        onSecondary: deepNavy,
        error: Color(0xFFFF6B6B),
        onError: Colors.white,
        outline: Color(0xFF2A3D54),
      ),
      appBarTheme: const AppBarTheme(
        backgroundColor: navyAccent,
        foregroundColor: onSurface,
        elevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          color: onSurface,
          fontSize: 18,
          fontWeight: FontWeight.w600,
          letterSpacing: 0.5,
        ),
        iconTheme: IconThemeData(color: accentBlue),
      ),
      cardTheme: const CardThemeData(
        color: surfaceColor,
        elevation: 0,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.all(Radius.circular(16)),
          side: BorderSide(color: Color(0xFF2A3D54), width: 1),
        ),
        margin: EdgeInsets.symmetric(horizontal: 16, vertical: 6),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: navyAccent,
        labelStyle: const TextStyle(color: subtleText),
        hintStyle: TextStyle(color: subtleText.withAlpha(153)),
        prefixIconColor: accentBlue,
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFF2A3D54), width: 1),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: accentBlue, width: 1.5),
        ),
        errorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 1),
        ),
        focusedErrorBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(12),
          borderSide: const BorderSide(color: Color(0xFFFF6B6B), width: 1.5),
        ),
        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      ),
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: accentBlue,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: accentBlue,
          side: const BorderSide(color: accentBlue, width: 1.5),
          padding: const EdgeInsets.symmetric(vertical: 14, horizontal: 24),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(12),
          ),
          textStyle: const TextStyle(
            fontSize: 15,
            fontWeight: FontWeight.w600,
            letterSpacing: 0.3,
          ),
        ),
      ),
      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: accentBlue,
          textStyle: const TextStyle(
            fontSize: 14,
            fontWeight: FontWeight.w500,
          ),
        ),
      ),
      floatingActionButtonTheme: const FloatingActionButtonThemeData(
        backgroundColor: accentBlue,
        foregroundColor: Colors.white,
        elevation: 4,
        shape: CircleBorder(),
      ),
      dividerTheme: const DividerThemeData(
        color: Color(0xFF2A3D54),
        thickness: 1,
      ),
      iconTheme: const IconThemeData(
        color: subtleText,
        size: 22,
      ),
      listTileTheme: const ListTileThemeData(
        tileColor: Colors.transparent,
        iconColor: accentBlue,
        textColor: onSurface,
      ),
      snackBarTheme: const SnackBarThemeData(
        backgroundColor: surfaceColor,
        contentTextStyle: TextStyle(color: onSurface),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(16)),
        ),
        behavior: SnackBarBehavior.floating,
      ),
      chipTheme: ChipThemeData(
        backgroundColor: navyAccent,
        labelStyle: const TextStyle(color: onSurface, fontSize: 12),
        side: const BorderSide(color: Color(0xFF2A3D54)),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(8),
        ),
      ),
      bottomNavigationBarTheme: const BottomNavigationBarThemeData(
        backgroundColor: navyAccent,
        selectedItemColor: accentBlue,
        unselectedItemColor: subtleText,
        type: BottomNavigationBarType.fixed,
        elevation: 0,
      ),
    );
  }
}
