import 'package:flutter/material.dart';

import 'ukuran.dart';
import 'warna.dart';

/// Nama keluarga font yang didaftarkan di pubspec.yaml.
const fontInter = 'Inter';

/// Membuat gaya teks Inter dengan ukuran, ketebalan, dan tinggi baris dalam piksel.
TextStyle _gaya(double ukuran, FontWeight tebal, double tinggiBaris, {double jarakHuruf = 0, Color? warna}) {
  return TextStyle(
    fontFamily: fontInter,
    fontSize: ukuran,
    fontWeight: tebal,
    height: tinggiBaris / ukuran,
    letterSpacing: jarakHuruf,
    color: warna ?? Warna.teks,
  );
}

/// Skala teks dari DESIGN3 (display, headline, body, label).
final TextTheme _teks = TextTheme(
  displaySmall: _gaya(32, FontWeight.w700, 40, jarakHuruf: -0.64),
  headlineLarge: _gaya(26, FontWeight.w700, 34, jarakHuruf: -0.39),
  headlineMedium: _gaya(22, FontWeight.w600, 28),
  headlineSmall: _gaya(18, FontWeight.w600, 24),
  titleLarge: _gaya(18, FontWeight.w600, 24),
  titleMedium: _gaya(16, FontWeight.w600, 22),
  titleSmall: _gaya(14, FontWeight.w600, 20),
  bodyLarge: _gaya(16, FontWeight.w400, 24),
  bodyMedium: _gaya(14, FontWeight.w400, 20),
  bodySmall: _gaya(12, FontWeight.w400, 16, warna: Warna.teksRedup),
  labelLarge: _gaya(14, FontWeight.w600, 20),
  labelMedium: _gaya(12, FontWeight.w600, 16, jarakHuruf: 0.24),
  labelSmall: _gaya(11, FontWeight.w700, 14, jarakHuruf: 0.44),
);

final _sudutKontrol = RoundedRectangleBorder(borderRadius: BorderRadius.circular(Ukuran.radiusKontrol));

OutlineInputBorder _garisIsian(Color warna, {double tebal = 1}) {
  return OutlineInputBorder(
    borderRadius: BorderRadius.circular(Ukuran.radiusKontrol),
    borderSide: BorderSide(color: warna, width: tebal),
  );
}

/// Tema aplikasi BioRoute. Semua warna diambil dari [Warna], jadi revisi tampilan cukup di satu tempat.
ThemeData buatTema() {
  const skemaWarna = ColorScheme(
    brightness: Brightness.light,
    primary: Warna.brand,
    onPrimary: Warna.latar,
    primaryContainer: Warna.brandMuda,
    onPrimaryContainer: Warna.brandTua,
    secondary: Warna.aksen,
    onSecondary: Warna.teks,
    secondaryContainer: Warna.aksenMuda,
    onSecondaryContainer: Warna.aksenTua,
    error: Warna.bahaya,
    onError: Warna.latar,
    errorContainer: Warna.bahayaMuda,
    onErrorContainer: Warna.bahayaTua,
    surface: Warna.latar,
    onSurface: Warna.teks,
    onSurfaceVariant: Warna.teksRedup,
    surfaceContainerLowest: Warna.latar,
    surfaceContainerLow: Warna.latar,
    surfaceContainer: Warna.latar,
    surfaceContainerHigh: Warna.latarRedup,
    surfaceContainerHighest: Warna.latarRedup,
    outline: Warna.garis,
    outlineVariant: Warna.garis,
    surfaceTint: Colors.transparent,
  );

  return ThemeData(
    useMaterial3: true,
    colorScheme: skemaWarna,
    fontFamily: fontInter,
    textTheme: _teks,
    scaffoldBackgroundColor: Warna.latar,
    dividerTheme: const DividerThemeData(color: Warna.garis, thickness: 1, space: 1),
    appBarTheme: AppBarTheme(
      backgroundColor: Warna.latar,
      foregroundColor: Warna.teks,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
      centerTitle: false,
      titleTextStyle: _teks.titleLarge,
      shape: const Border(bottom: BorderSide(color: Warna.garis)),
    ),
    // Kartu: putih, garis 1px, tanpa bayangan
    cardTheme: CardThemeData(
      color: Warna.latar,
      elevation: 0,
      margin: EdgeInsets.zero,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(Ukuran.radiusKartu),
        side: const BorderSide(color: Warna.garis),
      ),
    ),
    // Tombol utama: hijau brand, hijau tua saat ditekan
    filledButtonTheme: FilledButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, Ukuran.tinggiKontrol)),
        shape: WidgetStatePropertyAll(_sudutKontrol),
        textStyle: WidgetStatePropertyAll(_teks.labelLarge!.copyWith(fontSize: 16)),
        backgroundColor: WidgetStateProperty.resolveWith((keadaan) {
          if (keadaan.contains(WidgetState.disabled)) return Warna.garis;
          if (keadaan.contains(WidgetState.pressed)) return Warna.brandTua;
          return Warna.brand;
        }),
        foregroundColor: WidgetStateProperty.resolveWith((keadaan) {
          if (keadaan.contains(WidgetState.disabled)) return Warna.teksRedup;
          return Warna.latar;
        }),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    // Tombol kedua: putih bergaris, abu muda saat ditekan
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: ButtonStyle(
        minimumSize: const WidgetStatePropertyAll(Size(64, Ukuran.tinggiKontrol)),
        shape: WidgetStatePropertyAll(_sudutKontrol),
        textStyle: WidgetStatePropertyAll(_teks.labelLarge!.copyWith(fontSize: 16)),
        side: const WidgetStatePropertyAll(BorderSide(color: Warna.garis)),
        foregroundColor: WidgetStateProperty.resolveWith((keadaan) {
          if (keadaan.contains(WidgetState.disabled)) return Warna.teksRedup;
          return Warna.teks;
        }),
        backgroundColor: WidgetStateProperty.resolveWith((keadaan) {
          if (keadaan.contains(WidgetState.pressed)) return Warna.latarRedup;
          return Warna.latar;
        }),
        overlayColor: const WidgetStatePropertyAll(Colors.transparent),
      ),
    ),
    textButtonTheme: TextButtonThemeData(
      style: TextButton.styleFrom(foregroundColor: Warna.brand, textStyle: _teks.labelLarge, shape: _sudutKontrol),
    ),
    // Kolom isian: latar abu muda, garis hijau saat fokus
    inputDecorationTheme: InputDecorationTheme(
      filled: true,
      fillColor: Warna.latarRedup,
      contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 14),
      hintStyle: _teks.bodyLarge!.copyWith(color: Warna.teksRedup),
      labelStyle: _teks.bodyMedium!.copyWith(color: Warna.teksRedup),
      prefixIconColor: Warna.teksRedup,
      suffixIconColor: Warna.teksRedup,
      border: _garisIsian(Warna.garis),
      enabledBorder: _garisIsian(Warna.garis),
      focusedBorder: _garisIsian(Warna.brand, tebal: 1.5),
      errorBorder: _garisIsian(Warna.bahaya),
      focusedErrorBorder: _garisIsian(Warna.bahaya, tebal: 1.5),
      errorStyle: _teks.bodySmall!.copyWith(color: Warna.bahaya),
    ),
    // Chip: abu muda; saat terpilih hijau muda bergaris hijau dengan tanda centang
    chipTheme: ChipThemeData(
      backgroundColor: Warna.latarRedup,
      selectedColor: Warna.brandMuda,
      side: WidgetStateBorderSide.resolveWith(
        (keadaan) => BorderSide(color: keadaan.contains(WidgetState.selected) ? Warna.brand : Warna.garis),
      ),
      shape: const StadiumBorder(),
      labelStyle: _teks.labelMedium,
      showCheckmark: true,
      checkmarkColor: Warna.brand,
    ),
    checkboxTheme: CheckboxThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (keadaan) => keadaan.contains(WidgetState.selected) ? Warna.brand : Colors.transparent,
      ),
      side: const BorderSide(color: Warna.garis, width: 1.5),
    ),
    radioTheme: RadioThemeData(
      fillColor: WidgetStateProperty.resolveWith(
        (keadaan) => keadaan.contains(WidgetState.selected) ? Warna.brand : Warna.garis,
      ),
    ),
    // Navigasi bawah: putih, item aktif hijau dengan latar hijau muda
    navigationBarTheme: NavigationBarThemeData(
      backgroundColor: Warna.latar,
      surfaceTintColor: Colors.transparent,
      elevation: 0,
      height: 72,
      indicatorColor: Warna.brandMuda,
      iconTheme: WidgetStateProperty.resolveWith(
        (keadaan) => IconThemeData(color: keadaan.contains(WidgetState.selected) ? Warna.brand : Warna.teksRedup),
      ),
      labelTextStyle: WidgetStateProperty.resolveWith(
        (keadaan) =>
            _teks.labelMedium!.copyWith(color: keadaan.contains(WidgetState.selected) ? Warna.brand : Warna.teksRedup),
      ),
    ),
    dialogTheme: DialogThemeData(
      backgroundColor: Warna.latar,
      surfaceTintColor: Colors.transparent,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(Ukuran.radiusKartu)),
      titleTextStyle: _teks.headlineSmall,
      contentTextStyle: _teks.bodyMedium,
    ),
    bottomSheetTheme: const BottomSheetThemeData(
      backgroundColor: Warna.latar,
      surfaceTintColor: Colors.transparent,
      showDragHandle: true,
    ),
    snackBarTheme: SnackBarThemeData(
      behavior: SnackBarBehavior.floating,
      backgroundColor: Warna.teks,
      contentTextStyle: _teks.bodyMedium!.copyWith(color: Warna.latar),
      actionTextColor: Warna.aksen,
      shape: _sudutKontrol,
    ),
    progressIndicatorTheme: const ProgressIndicatorThemeData(color: Warna.brand, linearTrackColor: Warna.garis),
  );
}
