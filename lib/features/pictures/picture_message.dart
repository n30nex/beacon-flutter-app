import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../core/strings.dart';
import 'picture.dart';

class PictureDefaults extends InheritedWidget {
  const PictureDefaults({
    super.key,
    required this.automatic,
    required super.child,
  });

  final bool automatic;

  @override
  bool updateShouldNotify(PictureDefaults oldWidget) =>
      automatic != oldWidget.automatic;
}

class PictureMessage extends StatelessWidget {
  const PictureMessage({
    super.key,
    required this.text,
    required this.fallback,
    this.detail = false,
  });

  final String text;
  final Widget fallback;
  final bool detail;

  @override
  Widget build(BuildContext context) {
    final drawing = readPicture(text);
    if (drawing == null) return fallback;
    return _DrawingControls(
      key: ValueKey(text),
      drawing: drawing,
      raw: text,
      detail: detail,
    );
  }
}

class _DrawingControls extends StatefulWidget {
  const _DrawingControls({
    required super.key,
    required this.drawing,
    required this.raw,
    required this.detail,
  });

  final Drawing drawing;
  final String raw;
  final bool detail;

  @override
  State<_DrawingControls> createState() => _DrawingControlsState();
}

class _DrawingControlsState extends State<_DrawingControls> {
  bool? _expanded;
  bool _raw = false;

  @override
  Widget build(BuildContext context) {
    final prefs = context.dependOnInheritedWidgetOfExactType<PictureDefaults>();
    final expanded = _expanded ?? prefs?.automatic ?? false;
    final picture = widget.drawing;
    final size = '${picture.format}, ${picture.width}×${picture.height}';
    final action = expanded ? tr('Hide image') : tr('View image');
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (widget.detail) Text(tr('Message')),
        Wrap(
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            TextButton.icon(
              onPressed: () => setState(() => _expanded = !expanded),
              icon: const Icon(Icons.image_outlined, size: 18),
              label: Text('$action ($size)'),
            ),
            if (widget.detail) Text(picture.palette),
            TextButton(
              onPressed: () => setState(() => _raw = !_raw),
              child: Text(_raw ? tr('Hide raw') : tr('Show raw')),
            ),
          ],
        ),
        if (expanded) ...[
          LayoutBuilder(
            builder: (context, box) {
              final edge = math.max(picture.width, picture.height);
              final scale = (math.min(256.0, box.maxWidth) ~/ edge).clamp(
                1,
                16,
              );
              return Semantics(
                image: true,
                label: size,
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: CustomPaint(
                    size: Size(
                      picture.width * scale.toDouble(),
                      picture.height * scale.toDouble(),
                    ),
                    painter: picture.painter,
                  ),
                ),
              );
            },
          ),
          if (picture.caption.isNotEmpty) Text(picture.caption),
        ],
        if (_raw) SelectableText(widget.raw),
      ],
    );
  }
}
