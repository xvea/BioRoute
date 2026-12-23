import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../logika/validasi.dart';
import '../../logika/validasi_akun.dart';
import '../../model/status.dart';
import '../../state/bioroute_state.dart';
import '../../tema/ukuran.dart';
import '../../tema/warna.dart';
import '../../widget/kartu.dart';
import '../../widget/route_badge.dart';
import '../../widget/tata_letak.dart';
import '../../widget/tombol_kirim.dart';

/// Kecamatan di Kabupaten Banyumas yang paling dekat dengan Purwokerto (pilihan cepat di form).
const daftarKecamatan = [
  'Purwokerto Utara',
  'Purwokerto Timur',
  'Purwokerto Selatan',
  'Purwokerto Barat',
  'Sokaraja',
  'Kembaran',
  'Baturraden',
  'Sumbang',
  'Kedungbanteng',
  'Karanglewas',
  'Patikraja',
];

/// M1 Daftar Mitra. Akun baru berstatus Menunggu sampai diverifikasi admin di web.
class LayarDaftar extends StatefulWidget {
  const LayarDaftar({super.key});

  @override
  State<LayarDaftar> createState() => _LayarDaftarState();
}

class _LayarDaftarState extends State<LayarDaftar> with KirimSekali {
  final _form = GlobalKey<FormState>();
  final _nama = TextEditingController();
  final _penanggungJawab = TextEditingController();
  final _telepon = TextEditingController();
  final _email = TextEditingController();
  final _alamat = TextEditingController();
  final _kapasitas = TextEditingController();

  var _peran = PeranMitra.sumber;
  String? _kecamatan;
  final _kategoriDipilih = <String>{};
  String? _jalurId;

  // Pesan error untuk pilihan yang bukan TextField (kategori/jalur), muncul setelah tombol kirim ditekan
  String? _errorPilihan;

  @override
  void dispose() {
    for (final c in [_nama, _penanggungJawab, _telepon, _email, _alamat, _kapasitas]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _cekPilihan() {
    if (_peran == PeranMitra.sumber && _kategoriDipilih.isEmpty) return 'Pilih minimal satu kategori material.';
    if (_peran == PeranMitra.pengolah && _jalurId == null) return 'Pilih jalur pemanfaatan yang dilayani.';
    return null;
  }

  Future<void> _kirim() async {
    final isianBenar = _form.currentState!.validate();
    setState(() => _errorPilihan = _cekPilihan());
    if (!isianBenar || _errorPilihan != null) return;

    final kapasitas = ubahKeAngka(_kapasitas.text);
    final data = context.read<BioRouteState>();
    final hasil = await kirimSekali(
      () => data.daftar(
        peran: _peran,
        nama: _nama.text,
        penanggungJawab: _penanggungJawab.text,
        telepon: _telepon.text,
        email: _email.text,
        alamat: _alamat.text,
        kecamatan: _kecamatan ?? '',
        kategoriIds: _kategoriDipilih.toList(),
        estimasiKgPerHari: _peran == PeranMitra.sumber ? kapasitas : null,
        jalurId: _jalurId,
        kapasitasKgPerHari: _peran == PeranMitra.pengolah ? kapasitas : null,
      ),
    );
    if (!mounted || hasil == null) return;
    if (!hasil.berhasil) {
      tampilkanPesan(context, hasil.pesanError!, error: true);
      return;
    }

    await showDialog<void>(
      context: context,
      builder: (context) => AlertDialog(
        icon: const Icon(Icons.mark_email_read_outlined, color: Warna.brand, size: 40),
        title: const Text('Pendaftaran terkirim'),
        content: const Text(
          'Admin BioRoute akan memeriksa data kamu. Kamu bisa masuk setelah akun diverifikasi.',
          textAlign: TextAlign.center,
        ),
        actions: [
          FilledButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Kembali ke halaman masuk')),
        ],
      ),
    );
    if (mounted) Navigator.of(context).pop();
  }

  @override
  Widget build(BuildContext context) {
    final data = context.watch<BioRouteState>();
    final teks = Theme.of(context).textTheme;
    final sumber = _peran == PeranMitra.sumber;

    return Scaffold(
      appBar: AppBar(title: const Text('Daftar Mitra')),
      body: Form(
        key: _form,
        child: ListView(
          padding: const EdgeInsets.all(Ukuran.tepiLayar),
          children: [
            Text('Daftar sebagai', style: teks.titleMedium),
            const SizedBox(height: Ukuran.jarakSedang),
            SegmentedButton<PeranMitra>(
              segments: const [
                ButtonSegment(
                  value: PeranMitra.sumber,
                  label: Text('Mitra Sumber'),
                  icon: Icon(Icons.storefront_outlined),
                ),
                ButtonSegment(
                  value: PeranMitra.pengolah,
                  label: Text('Mitra Pengolah'),
                  icon: Icon(Icons.factory_outlined),
                ),
              ],
              selected: {_peran},
              showSelectedIcon: false,
              style: SegmentedButton.styleFrom(
                selectedBackgroundColor: Warna.brandMuda,
                selectedForegroundColor: Warna.brandTua,
                side: const BorderSide(color: Warna.garis),
              ),
              onSelectionChanged: (pilihan) => setState(() {
                _peran = pilihan.first;
                _errorPilihan = null;
              }),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            Text(
              sumber
                  ? 'Untuk dapur, katering, pasar, atau usaha yang menghasilkan residu pangan organik.'
                  : 'Untuk pengolah kompos atau budidaya BSF / maggot yang menerima residu organik.',
              style: teks.bodySmall,
            ),
            const SizedBox(height: Ukuran.jarakBagian),
            Text('Data usaha', style: teks.titleMedium),
            const SizedBox(height: Ukuran.jarakSedang),
            TextFormField(
              key: const Key('isian-nama'),
              controller: _nama,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Nama usaha', prefixIcon: Icon(Icons.store_outlined)),
              validator: cekNamaUsaha,
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            TextFormField(
              key: const Key('isian-penanggung-jawab'),
              controller: _penanggungJawab,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(
                labelText: 'Nama penanggung jawab',
                prefixIcon: Icon(Icons.person_outline),
              ),
              validator: (teks) => cekWajib(teks, 'Nama penanggung jawab'),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            TextFormField(
              key: const Key('isian-telepon'),
              controller: _telepon,
              keyboardType: TextInputType.phone,
              decoration: const InputDecoration(
                labelText: 'Nomor telepon / WhatsApp',
                hintText: '0812-3456-7890',
                prefixIcon: Icon(Icons.phone_outlined),
              ),
              validator: cekTelepon,
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            TextFormField(
              key: const Key('isian-email-daftar'),
              controller: _email,
              keyboardType: TextInputType.emailAddress,
              autocorrect: false,
              decoration: const InputDecoration(labelText: 'Email', prefixIcon: Icon(Icons.mail_outline)),
              validator: cekEmail,
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            TextFormField(
              key: const Key('isian-alamat'),
              controller: _alamat,
              minLines: 2,
              maxLines: 3,
              decoration: const InputDecoration(labelText: 'Alamat lengkap', prefixIcon: Icon(Icons.place_outlined)),
              validator: (teks) => cekWajib(teks, 'Alamat'),
            ),
            const SizedBox(height: Ukuran.jarakSedang),
            DropdownButtonFormField<String>(
              key: const Key('pilihan-kecamatan'),
              initialValue: _kecamatan,
              decoration: const InputDecoration(labelText: 'Kecamatan', prefixIcon: Icon(Icons.map_outlined)),
              items: [for (final k in daftarKecamatan) DropdownMenuItem(value: k, child: Text(k))],
              onChanged: (nilai) => setState(() => _kecamatan = nilai),
              validator: (nilai) => nilai == null ? 'Pilih kecamatan.' : null,
            ),
            const SizedBox(height: Ukuran.jarakBagian),
            if (sumber) ...[
              Text('Kategori residu yang biasa dihasilkan', style: teks.titleMedium),
              const SizedBox(height: Ukuran.jarakSedang),
              Wrap(
                spacing: Ukuran.jarakKecil,
                runSpacing: Ukuran.jarakKecil,
                children: [
                  for (final kategori in data.kategoriAktif)
                    FilterChip(
                      label: Text(kategori.nama),
                      selected: _kategoriDipilih.contains(kategori.id),
                      onSelected: (pilih) => setState(() {
                        pilih ? _kategoriDipilih.add(kategori.id) : _kategoriDipilih.remove(kategori.id);
                        _errorPilihan = null;
                      }),
                    ),
                ],
              ),
            ] else ...[
              Text('Jalur pemanfaatan yang dilayani', style: teks.titleMedium),
              const SizedBox(height: Ukuran.jarakSedang),
              RadioGroup<String>(
                groupValue: _jalurId,
                onChanged: (nilai) => setState(() {
                  _jalurId = nilai;
                  _errorPilihan = null;
                }),
                child: Column(
                  children: [
                    for (final jalur in data.jalurAktif)
                      Padding(
                        padding: const EdgeInsets.only(bottom: Ukuran.jarakKecil),
                        child: Kartu(
                          padding: const EdgeInsets.symmetric(horizontal: 4, vertical: 4),
                          warna: _jalurId == jalur.id ? Warna.brandMuda : null,
                          onTap: () => setState(() {
                            _jalurId = jalur.id;
                            _errorPilihan = null;
                          }),
                          child: Row(
                            children: [
                              Radio<String>(value: jalur.id),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    RouteBadge(jalur: jalur),
                                    const SizedBox(height: 4),
                                    Text(jalur.materialDiterima, style: teks.bodySmall),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ],
            if (_errorPilihan != null) ...[
              const SizedBox(height: Ukuran.jarakKecil),
              Text(_errorPilihan!, style: teks.bodySmall!.copyWith(color: Warna.bahaya)),
            ],
            const SizedBox(height: Ukuran.jarakBesar),
            TextFormField(
              key: const Key('isian-kapasitas'),
              controller: _kapasitas,
              keyboardType: const TextInputType.numberWithOptions(decimal: true),
              decoration: InputDecoration(
                labelText: sumber ? 'Perkiraan residu per hari (opsional)' : 'Kapasitas olah per hari (opsional)',
                suffixText: 'kg',
                prefixIcon: const Icon(Icons.scale_outlined),
              ),
              validator: (teks) => cekBerat(teks, wajib: false),
            ),
            const SizedBox(height: Ukuran.jarakBagian),
            const KotakInfo(
              teks: 'Admin BioRoute akan memeriksa data pendaftaran. Kamu bisa masuk setelah akun diverifikasi.',
            ),
            const SizedBox(height: Ukuran.jarakBesar),
          ],
        ),
      ),
      bottomNavigationBar: BilahAksiBawah(
        children: [
          TombolKirim(label: 'Kirim pendaftaran', mengirim: mengirim, tungguLama: tungguLama, onPressed: _kirim),
        ],
      ),
    );
  }
}
