import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/tata_letak.dart';
import 'layar_daftar.dart';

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
  var _sedangMasuk = false;
  String? _pesanError;

  @override
  void dispose() {
    _email.dispose();
    _sandi.dispose();
    super.dispose();
  }

  Future<void> _masuk() async {
    if (_sedangMasuk) return;
    FocusScope.of(context).unfocus();
    setState(() {
      _sedangMasuk = true;
      _pesanError = null;
    });
    final hasil = await context.read<BioRouteState>().masuk(_email.text, _sandi.text);
    if (!mounted) return;
    setState(() {
      _sedangMasuk = false;
      if (!hasil.berhasil) _pesanError = hasil.pesanError;
    });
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
              onPressed: _sedangMasuk ? null : _masuk,
              iconAlignment: IconAlignment.end,
              icon: _sedangMasuk
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: Colors.white),
                    )
                  : const Icon(Icons.arrow_forward),
              label: Text(_sedangMasuk ? 'Memeriksa...' : 'Masuk'),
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
              style: teks.labelSmall!.copyWith(color: Warna.teksRedup),
            ),
          ],
        ),
      ),
    );
  }
}
