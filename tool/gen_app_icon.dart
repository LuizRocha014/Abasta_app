// Gera os PNGs do launcher icon a partir do SVG de marca, usando o próprio
// renderer do Flutter (sem ferramenta externa de SVG→PNG).
//
// Rodar com:  flutter test tool/gen_app_icon.dart
//
// Saídas (1024×1024):
//   assets/icon/app_icon.png             — ícone cheio (tile ink + marca)
//   assets/icon/app_icon_foreground.png  — mesmo ícone com "respiro" para a
//                                          safe-zone do adaptive icon do Android
//                                          (sobre fundo ink, fica uniforme).
import 'dart:io';
import 'dart:ui' as ui;

import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:flutter_test/flutter_test.dart';

const _size = 1024;

Future<void> _renderSvgToFile(
  String svgPath,
  String outPath, {
  required double coverage, // fração do canvas ocupada pela arte
}) async {
  final svg = File(svgPath).readAsStringSync();
  final info = await vg.loadPicture(SvgStringLoader(svg), null);

  final recorder = ui.PictureRecorder();
  final canvas = Canvas(recorder);

  final src = info.size.width; // viewBox 96
  final target = _size * coverage;
  final scale = target / src;
  final offset = (_size - target) / 2;
  canvas.translate(offset, offset);
  canvas.scale(scale);
  canvas.drawPicture(info.picture);

  final picture = recorder.endRecording();
  final image = await picture.toImage(_size, _size);
  final bytes = await image.toByteData(format: ui.ImageByteFormat.png);
  picture.dispose();
  image.dispose();

  final out = File(outPath);
  out.parent.createSync(recursive: true);
  out.writeAsBytesSync(bytes!.buffer.asUint8List());
}

void main() {
  // O app-icon (tile ink + marca) renderiza de forma confiável; usamos ele para
  // os dois PNGs. O foreground recebe mais margem para caber na safe-zone.
  testWidgets('gera app_icon.png', (tester) async {
    await _renderSvgToFile(
      'assets/images/app-icon.svg',
      'assets/icon/app_icon.png',
      coverage: 1.0,
    );
    expect(File('assets/icon/app_icon.png').existsSync(), isTrue);
  });

  testWidgets('gera app_icon_foreground.png', (tester) async {
    await _renderSvgToFile(
      'assets/images/app-icon.svg',
      'assets/icon/app_icon_foreground.png',
      coverage: 0.72,
    );
    expect(File('assets/icon/app_icon_foreground.png').existsSync(), isTrue);
  });
}
