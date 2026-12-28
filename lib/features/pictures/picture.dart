import 'package:flutter/material.dart';
import 'package:mcoimg/helpers/mcoimg/mcoimg_v3_codec.dart';
import 'package:mcoimg/helpers/mcoimg/mcoimg_v4_codec.dart';
import 'package:mcoimg/helpers/mcoimg/mcoimg_v4_model.dart';
import 'package:mcoimg/widgets/mcoimg/mcoimg_renderer.dart';

typedef Drawing = ({
  String format,
  int width,
  int height,
  String palette,
  String caption,
  CustomPainter painter,
});

// Never cache ordinary chat text. Include failures so a bad packet stays cheap.
final _recent = <String, Drawing?>{};

Drawing? readPicture(String input) {
  final text = input.trim();
  if (text.length > 512 || text.length < 9) return null;
  if (!text.startsWith('im3:') && !text.startsWith('im4:')) return null;
  if (_recent.containsKey(text)) {
    final hit = _recent.remove(text);
    _recent[text] = hit;
    return hit;
  }
  final result = _decode(text);
  if (_recent.length >= 8) _recent.remove(_recent.keys.first);
  _recent[text] = result;
  return result;
}

Drawing? _decode(String text) {
  try {
    if (text.startsWith('im3:')) {
      final bytes = MCOImageV3Codec.appPayloadWithoutSenderFromText(text);
      if (MCOImageV3Codec.textFromAppPayloadWithoutSender(bytes) != text) {
        return null;
      }
      final image = MCOImageV3Codec().decodeAppPayloadWithoutSender(bytes);
      return (
        format: 'im3',
        width: image.width,
        height: image.height,
        palette: image.paletteProfile.name,
        caption: '',
        painter: McoimgRasterPainter(image: image, showCheckerboard: false),
      );
    }
    final image = const MCOImageV4Codec().decodeText(text).document;
    final lines = <String>[];
    void visit(List<MCOImageV4Figure> figures) {
      for (final figure in figures) {
        if (figure is MCOImageV4Group) visit(figure.figures);
        if (figure is MCOImageV4Text) {
          final line = figure.text.replaceAll('\n', ' ').trim();
          if (line.isNotEmpty && lines.lastOrNull != line) lines.add(line);
        }
      }
    }

    visit(image.figures);
    return (
      format: 'im4',
      width: image.width,
      height: image.height,
      palette: image.paletteProfile.name,
      caption: lines.join(' · '),
      painter: McoimgVectorPainter(document: image, antiAlias: false),
    );
  } catch (_) {
    // A malformed or unsupported packet must leave the message readable.
    return null;
  }
}
