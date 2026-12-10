import 'package:flutter/material.dart';

import '../tema/ukuran.dart';
import '../tema/warna.dart';

/// Kartu putih bergaris tipis (tanpa bayangan), sama dengan komponen Kartu di web.
/// Kalau [onTap] diisi, seluruh kartu bisa diketuk.
class Kartu extends StatelessWidget {
  const Kartu({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(Ukuran.jarakBesar),
    this.warna,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? warna;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final sudut = BorderRadius.circular(Ukuran.radiusKartu);
    return Material(
      color: warna ?? Warna.latar,
      shape: RoundedRectangleBorder(
        borderRadius: sudut,
        side: const BorderSide(color: Warna.garis),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}
