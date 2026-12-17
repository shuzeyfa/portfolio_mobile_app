import 'dart:io';

import 'package:flutter/services.dart';

/// Loads the real Geist / Geist Mono / MaterialIcons fonts into a widget test
/// so text metrics match the device (the default test font is much wider).
Future<void> loadPortfolioFonts() async {
  final geist = FontLoader('Geist')
    ..addFont(rootBundle.load('assets/fonts/Geist-Variable.ttf'));
  await geist.load();
  final mono = FontLoader('Geist Mono')
    ..addFont(rootBundle.load('assets/fonts/GeistMono-Variable.ttf'));
  await mono.load();
  final iconBytes = File(
    '/home/shuzeyfa/development/flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf',
  ).readAsBytesSync();
  final icons = FontLoader('MaterialIcons')
    ..addFont(Future.value(ByteData.view(iconBytes.buffer)));
  await icons.load();
}
