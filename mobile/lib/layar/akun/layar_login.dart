import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../data/mitra_dummy.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/tata_letak.dart';
import 'layar_daftar.dart';

/// Akun demo yang ditampilkan di lembar "Akun demo" (memudahkan presentasi).
const akunDemo = [
  (peran: 'Mitra Sumber', nama: 'Dapur Sehat Purwokerto', email: 'rina@dapursehat.id'),
  (peran: 'Mitra Pengolah · BSF / Maggot', nama: 'Rumah Maggot Banyumas', email: 'budi@rumahmaggot.id'),
  (peran: 'Mitra Pengolah · Kompos', nama: 'Kompos Tani Lestari', email: 'agus@kompostani.id'),
];

/// M0 Masuk. Satu layar masuk untuk Mitra Sumber dan Mitra Pengolah; peran ditentukan dari akunnya.
class LayarLogin extends StatefulWidget {
  const LayarLogin({super.key});

  @override
  State<LayarLogin> createState() => _LayarLoginState();
}

class _LayarLoginState extends State<LayarLogin> {
  final _email = TextEditingController();
  final _sandi = TextEditingController();
  var _sandiTersembunyi = true;
  String? _pesanError;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  void _masuk() {
    FocusScope.of(context).unfocus();
    final hasil = context.read<BioRouteState>().masuk(_email.text, _sandi.text);
    // Kalau berhasil, GerbangAplikasi otomatis menampilkan kerangka tab, jadi di sini cukup menangani gagal
    if (!hasil.berhasil) setState(() => _pesanError = hasil.pesanError);
  }

  void _pakaiAkunDemo(String email) {
    Navigator.of(context).pop();
    setState(() {
      _email.text = email;
      _sandi.text = kataSandiDemo;
      _pesanError = null;
    });
  }

  void _bukaAkunDemo() {
    final teks = Theme.of(context).textTheme;
    showModalBottomSheet<void>(
      context: context,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(Ukuran.tepiLayar, 0, Ukuran.tepiLayar, Ukuran.tepiLayar),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Akun demo', style: teks.headlineSmall),
              const SizedBox(height: 4),
              Text('Kata sandi semua akun: $kataSandiDemo', style: teks.bodySmall),
              const SizedBox(height: Ukuran.jarakSedang),
              for (final akun in akunDemo)
                ListTile(
                  contentPadding: EdgeInsets.zero,
                  leading: const Icon(Icons.account_circle_outlined, color: Warna.brand),
                  title: Text(akun.nama, style: teks.titleSmall),
                  subtitle: Text('${akun.peran}\n${akun.email}', style: teks.bodySmall),
                  isThreeLine: true,
                  onTap: () => _pakaiAkunDemo(akun.email),
                ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return Scaffold(
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: Ukuran.jarakBagian),
          children: [
            const SizedBox(height: Ukuran.jarakBagian),
            Center(
              child: Container(
                width: 72,
                height: 72,
                decoration: BoxDecoration(color: Warna.brandMuda, borderRadius: BorderRadius.circular(20)),
                child: const Icon(Icons.eco_outlined, color: Warna.brand, size: 36),
              ),
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            Text(
              'BioRoute',
              textAlign: TextAlign.center,
              style: teks.displaySmall!.copyWith(color: Warna.brandTua),
            ),
            const SizedBox(height: Ukuran.jarakKecil),
            Center(
              child: Container(
                padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                decoration: const ShapeDecoration(color: Warna.brandMuda, shape: StadiumBorder()),
                child: Text('MITRA SUMBER & PENGOLAH', style: teks.labelSmall!.copyWith(color: Warna.brandTua)),
              ),
            ),
            const SizedBox(height: Ukuran.jarakBagian),
            Text('Selamat datang kembali', textAlign: TextAlign.center, style: teks.headlineMedium),
            const SizedBox(height: Ukuran.jarakKecil),
            Text(
              'Masuk untuk mencatat residu organik dan memantau penyalurannya.',
              textAlign: TextAlign.center,
              style: teks.bodyLarge!.copyWith(color: Warna.teksRedup),
            ),
            const SizedBox(height: Ukuran.jarakBagian),
            Text('Email', style: teks.labelLarge),
            const SizedBox(height: Ukuran.jarakKecil),
            TextField(
              key: const Key('isian-email'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              textInputAction: TextInputAction.next,
              decoration: const InputDecoration(
                hintText: 'Masukkan email terdaftar',
                prefixIcon: Icon(Icons.mail_outline),
              ),
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            Text('Kata sandi', style: teks.labelLarge),
            const SizedBox(height: Ukuran.jarakKecil),
            TextField(
              key: const Key('isian-sandi'),
              controller: _sandi,
              obscureText: _sandiTersembunyi,
              textInputAction: TextInputAction.done,
              onSubmitted: (_) => _masuk(),
              decoration: InputDecoration(
                hintText: 'Masukkan kata sandi',
                prefixIcon: const Icon(Icons.lock_outline),
                suffixIcon: IconButton(
                  tooltip: _sandiTersembunyi ? 'Tampilkan kata sandi' : 'Sembunyikan kata sandi',
                  icon: Icon(_sandiTersembunyi ? Icons.visibility_outlined : Icons.visibility_off_outlined),
                  onPressed: () => setState(() => _sandiTersembunyi = !_sandiTersembunyi),
                ),
              ),
            ),
            if (_pesanError != null) ...[
              const SizedBox(height: Ukuran.jarakBesar),
              KotakInfo(teks: _pesanError!, jenis: JenisInfo.bahaya),
            ],
            const SizedBox(height: Ukuran.jarakBagian),
            FilledButton.icon(
              onPressed: _masuk,
              iconAlignment: IconAlignment.end,
              icon: const Icon(Icons.arrow_forward),
              label: const Text('Masuk'),
            ),
            const SizedBox(height: Ukuran.jarakBesar),
            Wrap(
              alignment: WrapAlignment.center,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                Text('Belum punya akun?', style: teks.bodyMedium!.copyWith(color: Warna.teksRedup)),
                TextButton(
                  onPressed: () =>
                      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LayarDaftar())),
                  child: const Text('Daftar sebagai mitra'),
                ),
              ],
            ),
            Center(
              child: TextButton.icon(
                onPressed: _bukaAkunDemo,
                icon: const Icon(Icons.badge_outlined, size: 18),
                label: const Text('Lihat akun demo'),
              ),
            ),
            const SizedBox(height: Ukuran.jarakBagian),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const Icon(Icons.info_outline, size: 16, color: Warna.teksRedup),
                const SizedBox(width: 6),
                Flexible(child: Text('Akun mitra aktif setelah diverifikasi oleh admin.', style: teks.bodySmall)),
              ],
            ),
            const SizedBox(height: Ukuran.jarakKecil),
            Text(
              'BIOROUTE PURWOKERTO · PENYALURAN RESIDU ORGANIK',
              textAlign: TextAlign.center,
              style: teks.labelSmall!.copyWith(color: Warna.teksRedup.withValues(alpha: 0.7)),
            ),
          ],
        ),
      ),
    );
  }
}
