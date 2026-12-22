import 'dart:io';

import 'package:flutter/services.dart';

/// Flutter tests use the "Ahem" font (every glyph is a full square), which makes
/// every text look 2 to 3 times too wide. This registers Roboto from the Flutter
/// SDK under the family names google_fonts gives Plus Jakarta Sans, so layout
/// checks use realistic text widths. Roboto is slightly narrower than Plus
/// Jakarta Sans, so tests also use a larger text scale as a safety margin.
Future<void> loadTestFonts() async {
  final root =
      Platform.environment['FLUTTER_ROOT'] ??
      File(Platform.resolvedExecutable).parent.parent.parent.parent.path;
  final dir = '$root/bin/cache/artifacts/material_fonts';

  Future<ByteData> read(String name) async {
    final bytes = await File('$dir/$name').readAsBytes();
    return ByteData.view(Uint8List.fromList(bytes).buffer);
  }

  final regular = read('Roboto-Regular.ttf');
  final medium = read('Roboto-Medium.ttf');
  final bold = read('Roboto-Bold.ttf');

  Future<void> register(String family, Future<ByteData> data) async {
    final loader = FontLoader(family)..addFont(data);
    await loader.load();
  }

  await register('PlusJakartaSans_regular', regular);
  await register('PlusJakartaSans_italic', regular);
  await register('PlusJakartaSans_500', medium);
  await register('PlusJakartaSans_600', bold);
  await register('PlusJakartaSans_700', bold);
  await register('Roboto', regular);
  final icons = File('$dir/MaterialIcons-Regular.otf');
  if (icons.existsSync()) {
    final data = icons.readAsBytes().then(
      (b) => ByteData.view(Uint8List.fromList(b).buffer),
    );
    await register('MaterialIcons', data);
  }
}
