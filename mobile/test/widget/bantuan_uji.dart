import 'package:bioroute/tema/tema.dart';
import 'package:flutter/material.dart';

/// Membungkus widget dengan tema BioRoute dan Scaffold, supaya widget bisa diuji sendirian.
Widget bungkus(Widget child) {
  return MaterialApp(
    theme: buatTema(),
    home: Scaffold(body: SingleChildScrollView(child: child)),
  );
}
