import 'package:flutter/material.dart';

/// Hijau tua turunan Zamrud, untuk tombol dan judul penting.
const warnaUtama = Color(0xFF0F6E56);

/// Zamrud dari palet TabungKu, untuk aksen.
const warnaZamrud = Color(0xFF10B981);

/// Warna pemasukan dan pengeluaran, dipakai konsisten di semua halaman.
const warnaPemasukan = Color(0xFF0F8F6A);
const warnaPengeluaran = Color(0xFFD9573A);

/// Latar halaman dan garis tipis pada kolom input.
const warnaLatar = Color(0xFFF5F8F6);
const warnaGaris = Color(0xFFE2E8E5);

ThemeData buatTema() {
  final skema = ColorScheme.fromSeed(
    seedColor: warnaUtama,
    primary: warnaUtama,
    surface: warnaLatar,
  );
  final garis = OutlineInputBorder(
    borderRadius: BorderRadius.circular(14),
    borderSide: const BorderSide(color: warnaGaris),
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skema,
    scaffoldBackgroundColor: warnaLatar,
    appBarTheme: const AppBarTheme(
      backgroundColor: warnaLatar,
      foregroundColor: Color(0xFF1B2A24),
      elevation: 0,
      scrolledUnderElevation: 0,
      centerTitle: false,
    ),
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Colors.white,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 16),
      border: garis,
      enabledBorder: garis,
      focusedBorder: garis.copyWith(
        borderSide: const BorderSide(color: warnaUtama, width: 1.6),
      ),
      errorBorder: garis.copyWith(
        borderSide: const BorderSide(color: warnaPengeluaran),
      ),
      focusedErrorBorder: garis.copyWith(
        borderSide: const BorderSide(color: warnaPengeluaran, width: 1.6),
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: warnaUtama,
        foregroundColor: Colors.white,
        minimumSize: const Size.fromHeight(52),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
        textStyle: const TextStyle(fontSize: 16, fontWeight: FontWeight.w600),
      ),
    ),
    chipTheme: ChipThemeData(
      backgroundColor: Colors.white,
      selectedColor: warnaZamrud.withOpacity(0.2),
      checkmarkColor: warnaUtama,
      side: const BorderSide(color: warnaGaris),
      labelStyle: const TextStyle(
        fontWeight: FontWeight.w500,
        color: Color(0xFF1B2A24),
      ),
      secondaryLabelStyle: const TextStyle(
        fontWeight: FontWeight.w600,
        color: Color(0xFF0B3D31),
      ),
    ),
  );
}