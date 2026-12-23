import 'package:flutter/material.dart';

import '../tema/warna.dart';

/// Satu tab di navigasi bawah.
class ItemTab {
  const ItemTab({
    required this.label,
    required this.ikon,
    required this.ikonAktif,
    required this.layar,
    this.jumlah = 0,
  });

  final String label;
  final IconData ikon;
  final IconData ikonAktif;
  final Widget layar;

  /// Angka kecil di ikon (misalnya jumlah batch yang menunggu). 0 = tidak ditampilkan.
  final int jumlah;
}

/// Kerangka layar bertab: isi tab di atas, navigasi bawah di bawah.
/// Isi setiap tab tetap tersimpan saat berpindah tab (IndexedStack), jadi isian form tidak hilang.
class KerangkaTab extends StatefulWidget {
  const KerangkaTab({super.key, required this.tab, this.onPindah, this.atasNavigasi});

  final List<ItemTab> tab;

  /// Dipanggil setiap kali tab berganti.
  final VoidCallback? onPindah;

  /// Isi tambahan tepat di atas navigasi bawah, misalnya pita status koneksi.
  final Widget? atasNavigasi;

  /// Pindah ke tab lain dari layar mana pun, termasuk dari layar yang dibuka dengan Navigator.push.
  /// Semua layar yang menumpuk di atas kerangka ditutup dulu, lalu tab berganti.
  /// Contoh: `KerangkaTab.pindah(context, TabSumber.batch);`
  static void pindah(BuildContext context, int indeks) {
    final kerangka = _KerangkaTabState._aktif;
    if (kerangka == null) return;
    Navigator.of(context).popUntil((rute) => rute.isFirst);
    kerangka._pindah(indeks);
  }

  @override
  State<KerangkaTab> createState() => _KerangkaTabState();
}

class _KerangkaTabState extends State<KerangkaTab> {
  // Hanya ada satu kerangka yang tampil dalam satu waktu, jadi cukup disimpan di sini.
  static _KerangkaTabState? _aktif;

  var _indeks = 0;

  @override
  void initState() {
    super.initState();
    _aktif = this;
  }

  @override
  void dispose() {
    if (_aktif == this) _aktif = null;
    super.dispose();
  }

  void _pindah(int indeks) {
    if (indeks == _indeks || indeks < 0 || indeks >= widget.tab.length) return;
    setState(() => _indeks = indeks);
    widget.onPindah?.call();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Column(
        children: [
          Expanded(
            child: IndexedStack(index: _indeks, children: [for (final tab in widget.tab) tab.layar]),
          ),
          ?widget.atasNavigasi,
        ],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: const BoxDecoration(
          border: Border(top: BorderSide(color: Warna.garis)),
        ),
        child: NavigationBar(
          selectedIndex: _indeks,
          onDestinationSelected: _pindah,
          destinations: [
            for (final tab in widget.tab)
              NavigationDestination(
                icon: Badge.count(count: tab.jumlah, isLabelVisible: tab.jumlah > 0, child: Icon(tab.ikon)),
                selectedIcon: Badge.count(
                  count: tab.jumlah,
                  isLabelVisible: tab.jumlah > 0,
                  child: Icon(tab.ikonAktif),
                ),
                label: tab.label,
              ),
          ],
        ),
      ),
    );
  }
}
