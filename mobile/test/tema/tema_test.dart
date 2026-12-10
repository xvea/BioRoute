import 'package:bioroute/tema/tema.dart';
import 'package:bioroute/tema/ukuran.dart';
import 'package:bioroute/tema/warna.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  final tema = buatTema();

  group('buatTema', () {
    test('semua gaya teks memakai font Inter', () {
      expect(tema.textTheme.bodyMedium!.fontFamily, fontInter);
      expect(tema.textTheme.headlineLarge!.fontFamily, fontInter);
      expect(tema.textTheme.labelSmall!.fontFamily, fontInter);
    });

    test('warna utama sama dengan token web', () {
      expect(tema.colorScheme.primary, Warna.brand);
      expect(tema.colorScheme.error, Warna.bahaya);
      expect(tema.scaffoldBackgroundColor, Warna.latar);
      expect(tema.colorScheme.outline, Warna.garis);
    });

    test('tombol utama hijau brand, hijau tua saat ditekan, abu saat nonaktif', () {
      final latar = tema.filledButtonTheme.style!.backgroundColor!;
      expect(latar.resolve({}), Warna.brand);
      expect(latar.resolve({WidgetState.pressed}), Warna.brandTua);
      expect(latar.resolve({WidgetState.disabled}), Warna.garis);
    });

    test('tombol utama setinggi 48 dengan sudut 12', () {
      final gaya = tema.filledButtonTheme.style!;
      expect(gaya.minimumSize!.resolve({})!.height, Ukuran.tinggiKontrol);
      final sudut = gaya.shape!.resolve({}) as RoundedRectangleBorder;
      expect(sudut.borderRadius, BorderRadius.circular(Ukuran.radiusKontrol));
    });

    test('kartu putih tanpa bayangan, sudut 16, garis 1px', () {
      final kartu = tema.cardTheme;
      expect(kartu.color, Warna.latar);
      expect(kartu.elevation, 0);
      final bentuk = kartu.shape as RoundedRectangleBorder;
      expect(bentuk.borderRadius, BorderRadius.circular(Ukuran.radiusKartu));
      expect(bentuk.side.color, Warna.garis);
      expect(bentuk.side.width, 1);
    });

    test('kolom isian berlatar abu muda dan bergaris hijau saat fokus', () {
      final isian = tema.inputDecorationTheme;
      expect(isian.filled, isTrue);
      expect(isian.fillColor, Warna.latarRedup);
      final fokus = isian.focusedBorder as OutlineInputBorder;
      expect(fokus.borderSide.color, Warna.brand);
      expect(fokus.borderRadius, BorderRadius.circular(Ukuran.radiusKontrol));
    });

    test('item navigasi bawah hijau saat aktif dan abu saat tidak aktif', () {
      final ikon = tema.navigationBarTheme.iconTheme!;
      expect(ikon.resolve({WidgetState.selected})!.color, Warna.brand);
      expect(ikon.resolve({})!.color, Warna.teksRedup);
    });

    test('chip terpilih bergaris hijau dengan tanda centang', () {
      final chip = tema.chipTheme;
      final garis = chip.side! as WidgetStateBorderSide;
      expect(garis.resolve({WidgetState.selected})!.color, Warna.brand);
      expect(garis.resolve({})!.color, Warna.garis);
      expect(chip.selectedColor, Warna.brandMuda);
      expect(chip.showCheckmark, isTrue);
    });
  });
}
