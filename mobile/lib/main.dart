import 'package:flutter/material.dart';

import 'tema/tema.dart';
import 'tema/ukuran.dart';
import 'tema/warna.dart';

void main() {
  runApp(const BioRouteApp());
}

/// Aplikasi mobile BioRoute untuk Mitra Sumber dan Mitra Pengolah.
class BioRouteApp extends StatelessWidget {
  const BioRouteApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'BioRoute',
      debugShowCheckedModeBanner: false,
      theme: buatTema(),
      home: const PratinjauTema(),
    );
  }
}

/// Layar sementara untuk mengecek tema. Nanti diganti layar Login.
class PratinjauTema extends StatelessWidget {
  const PratinjauTema({super.key});

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;

    return Scaffold(
      appBar: AppBar(title: const Text('Pratinjau Tema')),
      body: ListView(
        padding: const EdgeInsets.all(Ukuran.tepiLayar),
        children: [
          Text('BioRoute', style: teks.displaySmall!.copyWith(color: Warna.brandTua)),
          const SizedBox(height: Ukuran.jarakKecil),
          Text('Aplikasi sedang dibangun. Layar ini hanya untuk mengecek warna, font, dan komponen.',
              style: teks.bodyLarge!.copyWith(color: Warna.teksRedup)),
          const SizedBox(height: Ukuran.jarakBagian),
          Card(
            child: Padding(
              padding: const EdgeInsets.all(Ukuran.jarakBesar),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('Kartu', style: teks.titleMedium),
                  const SizedBox(height: Ukuran.jarakKecil),
                  Text('248 kg', style: teks.headlineLarge!.copyWith(color: Warna.brandTua)),
                  Text('Diterima mitra pengolah', style: teks.bodySmall),
                ],
              ),
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          const TextField(
            decoration: InputDecoration(
              hintText: 'Masukkan email terdaftar',
              prefixIcon: Icon(Icons.mail_outline),
            ),
          ),
          const SizedBox(height: Ukuran.jarakBesar),
          FilledButton(onPressed: () {}, child: const Text('Tombol utama')),
          const SizedBox(height: Ukuran.jarakSedang),
          OutlinedButton(onPressed: () {}, child: const Text('Tombol kedua')),
          const SizedBox(height: Ukuran.jarakSedang),
          TextButton(onPressed: () {}, child: const Text('Tautan')),
        ],
      ),
    );
  }
}
