import 'package:flutter/material.dart';

import '../model/mitra.dart';
import '../tema/warna.dart';

/// Logo BioRoute: kotak hijau berisi ikon tunas.
class LogoBioRoute extends StatelessWidget {
  const LogoBioRoute({super.key, this.ukuran = 40});

  final double ukuran;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: ukuran,
      height: ukuran,
      decoration: BoxDecoration(color: Warna.brand, borderRadius: BorderRadius.circular(ukuran * 0.3)),
      child: Icon(Icons.eco, color: Warna.latar, size: ukuran * 0.55),
    );
  }
}

/// Lingkaran hijau tua berisi inisial nama mitra, contoh "DS".
class AvatarInisial extends StatelessWidget {
  const AvatarInisial({super.key, required this.mitra, this.ukuran = 40, this.onTap});

  final Mitra? mitra;
  final double ukuran;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final avatar = CircleAvatar(
      radius: ukuran / 2,
      backgroundColor: Warna.brandTua,
      child: Text(
        mitra?.inisial ?? '?',
        style: Theme.of(context).textTheme.labelLarge!.copyWith(color: Warna.latar, fontSize: ukuran * 0.36),
      ),
    );
    if (onTap == null) return avatar;
    return Semantics(
      button: true,
      label: 'Buka profil',
      child: InkWell(onTap: onTap, customBorder: const CircleBorder(), child: avatar),
    );
  }
}

/// Bilah atas untuk layar tab (Beranda, Batch, dll.): logo, nama aplikasi, peran, dan avatar.
class KepalaAplikasi extends StatelessWidget implements PreferredSizeWidget {
  const KepalaAplikasi({super.key, required this.pengguna, this.onAvatar});

  final Mitra? pengguna;

  /// Dipanggil saat avatar diketuk (biasanya membuka tab Profil).
  final VoidCallback? onAvatar;

  static const tinggi = 68.0;

  @override
  Size get preferredSize => const Size.fromHeight(tinggi);

  @override
  Widget build(BuildContext context) {
    final teks = Theme.of(context).textTheme;
    return AppBar(
      toolbarHeight: tinggi,
      automaticallyImplyLeading: false,
      titleSpacing: 16,
      title: Row(
        children: [
          const LogoBioRoute(),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('BioRoute', style: teks.titleLarge!.copyWith(color: Warna.brandTua)),
              Text(
                (pengguna?.peran.label ?? 'Mitra').toUpperCase(),
                style: teks.labelSmall!.copyWith(color: Warna.teksRedup),
              ),
            ],
          ),
        ],
      ),
      actions: [
        Padding(
          padding: const EdgeInsets.only(right: 16),
          child: AvatarInisial(mitra: pengguna, onTap: onAvatar),
        ),
      ],
    );
  }
}
