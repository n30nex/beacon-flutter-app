import 'package:beacon/features/packets/payload_view.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';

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
