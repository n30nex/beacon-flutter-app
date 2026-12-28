import 'dart:convert';
import 'dart:io';

import 'package:beacon/core/preferences.dart';
import 'package:beacon/features/packets/payload_view.dart';
import 'package:beacon/features/pictures/picture.dart';
import 'package:beacon/features/pictures/picture_message.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:shared_preferences/shared_preferences.dart';

// MeshCore Open #739 interoperability fixtures.
const coffee3 = r'im3:wZV"eLAAXLAAAA:CE"AABtuWQAAA5FEABAAAAAAAAAoz%ZSAdZ>MozAAJ=0m|MCtEmb$&F0kY$72gA8)0m$BCt0mb$nG0kb$72AAfz%ZSA8Moz%Z3BAAAAAAA';
const coffee4 = r'im4:dZI@@X"S[JQAAABAAA:CE"AA5F:CCAAA%F:CAAAAAAAAnz%Z3B6y%Z>MBAa$O=(ZaSN=dbS"Emb$&F0Eb$;GyWb$O=TDQ$O=lDC"%Z>MuW>Moz%ZAAA';

Widget packet(String type, String text) => MaterialApp(
  home: Scaffold(
    body: SingleChildScrollView(
      child: PacketPayloadView(
        detail: {
          'parsedPayload': {
            'type': type,
            'decrypted': {type == 'GROUP_TEXT' ? 'content' : 'message': text},
          },
        },
        observation: const {},
        onOpen: (_, _) {},
      ),
    ),
  ),
);

void main() {
  test('matches the 134 web reference cases for IM4', () {
    final raw = File('test/packets/mcoimg-v4.json').readAsStringSync();
    final cases = jsonDecode(raw) as List<dynamic>;
    expect(cases, hasLength(134));
    for (final row in cases.cast<List<dynamic>>()) {
      final picture = readPicture(row.first as String);
      if (row[1] == 0) {
        expect(picture, isNull, reason: row.first as String);
      } else {
        expect(
          [picture?.width, picture?.height],
          row.skip(1).toList(),
          reason: row.first as String,
        );
      }
    }
  });

  test('rejects mixed text, malformed Base91 and unsupported data', () {
    for (final raw in [
      'IM3:${coffee3.substring(4)}',
      'sent $coffee3',
      '$coffee4 suffix',
      'im3:1n1(VLCA',
      'im3:g/LAAA0|GA',
      '${coffee4.substring(0, coffee4.length - 1)}Q',
      'im4:${'A' * 509}',
    ]) {
      expect(readPicture(raw), isNull, reason: raw);
    }
    expect(readPicture('im3:2n1(VLCA')?.width, 256);
    expect(readPicture('im4:uWkW/C[h!GitSXy+A+cA')?.caption, 'Hello mesh');
    expect(identical(readPicture(coffee3), readPicture(' $coffee3 ')), isTrue);
  });

  test('requires an explicit preference and remembers a later opt-out', () async {
    SharedPreferences.setMockInitialValues({});
    final prefs = await Preferences.load();
    expect(prefs.autoPictures, isFalse);
    await prefs.setAutoPictures(true);
    expect((await Preferences.load()).autoPictures, isTrue);
    await prefs.setAutoPictures(false);
    expect((await Preferences.load()).autoPictures, isFalse);
  });

  testWidgets('channel controls handle taps without opening the packet', (
    tester,
  ) async {
    var visits = 0;
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: PictureDefaults(
            automatic: true,
            child: InkWell(
              onTap: () => visits++,
              child: const PictureMessage(
                text: coffee3,
                fallback: Text(coffee3),
              ),
            ),
          ),
        ),
      ),
    );
    await tester.tap(find.text('Hide image (im3, 16×16)'));
    await tester.pumpAndSettle();
    expect(find.text('View image (im3, 16×16)'), findsOneWidget);
    expect(visits, 0);
  });

  for (final (type, text, format) in [
    ('GROUP_TEXT', coffee3, 'im3'),
    ('TEXT_MESSAGE', coffee4, 'im4'),
  ]) {
    testWidgets('keeps $format private until tapped in $type', (tester) async {
      await tester.pumpWidget(packet(type, text));
      await tester.pumpAndSettle();
      final show = find.text('View image ($format, 16×16)');
      expect(show, findsOneWidget);
      expect(find.text(text), findsNothing);
      expect(find.text('master8'), findsOneWidget);
      await tester.tap(find.text('Show raw'));
      await tester.pumpAndSettle();
      expect(find.text(text), findsOneWidget);
      await tester.tap(find.text('Hide raw'));
      await tester.pumpAndSettle();
      await tester.tap(show);
      await tester.pumpAndSettle();
      final hide = find.text('Hide image ($format, 16×16)');
      expect(hide, findsOneWidget);
      await tester.tap(hide);
      await tester.pumpAndSettle();
      expect(show, findsOneWidget);
      expect(tester.takeException(), isNull);
    });
  }

  testWidgets('keeps malformed pictures as ordinary text', (tester) async {
    const raw = 'im3:1n1(VLCA';
    await tester.pumpWidget(packet('GROUP_TEXT', raw));
    await tester.pumpAndSettle();
    expect(find.text(raw), findsOneWidget);
    expect(find.text('Show raw'), findsNothing);
  });
}
