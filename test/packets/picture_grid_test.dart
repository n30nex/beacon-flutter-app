import 'dart:ui' as ui;

import 'package:beacon/features/pictures/picture.dart';
import 'package:flutter_test/flutter_test.dart';

import 'picture_examples.dart';

// Each cell is a master8 colour index in MeshCore Open's #739 coffee fixture.
const _rows = [
  '0000000010000000',
  '0000010100010000',
  '0000100010100000',
  '0000010100010000',
  '0000000000000000',
  '0022222222222000',
  '0022222222222000',
  '0023333333332220',
  '0023033333332020',
  '0023033333332020',
  '0023033333332020',
  '0023333333332220',
  '0023333333332000',
  '0002222222220000',
  '0111111111111110',
  '0000000000000000',
];
const _rgb = [0xffffff, 0x8d8d8d, 0x000000, 0xfe2400];

void main() {
  for (final text in [coffee3, coffee4]) {
    test(
      'paints all 256 reference cells for ${text.substring(0, 3)}',
      () async {
        final picture = readPicture(text)!;
        final recorder = ui.PictureRecorder();
        picture.painter.paint(ui.Canvas(recorder), const ui.Size.square(256));
        final painting = recorder.endRecording();
        final image = await painting.toImage(256, 256);
        try {
          final rgba = await image.toByteData();
          for (var y = 0; y < 16; y++) {
            for (var x = 0; x < 16; x++) {
              final offset = 4 * ((16 * y + 8) * 256 + 16 * x + 8);
              final expected = _rgb[int.parse(_rows[y][x])];
              expect(
                rgba!.getUint32(offset),
                (expected << 8) | 255,
                reason: 'cell ($x, $y)',
              );
            }
          }
        } finally {
          image.dispose();
          painting.dispose();
        }
      },
    );
  }
}
