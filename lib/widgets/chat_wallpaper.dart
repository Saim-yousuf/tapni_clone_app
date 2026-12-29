import 'package:flutter/material.dart';
import 'package:tapni_app/utils/whatsapp_ui.dart';

class ChatWallpaper extends StatelessWidget {
  final Widget child;

  static const Color bubbleFill = Color(0xFFF1F2F4);

  const ChatWallpaper({super.key, required this.child});

  @override
  Widget build(BuildContext context) {
    return ColoredBox(
      color: WaUi.surface,
      child: Stack(
        fit: StackFit.expand,
        children: [
          const RepaintBoundary(child: CustomPaint(painter: _DoodlePainter())),
          child,
        ],
      ),
    );
  }
}

class _DoodlePainter extends CustomPainter {
  const _DoodlePainter();

  static const _icons = [
    Icons.qr_code_2_rounded,
    Icons.chat_bubble_outline_rounded,
    Icons.local_offer_outlined,
    Icons.favorite_border_rounded,
    Icons.storefront_outlined,
    Icons.card_giftcard_outlined,
    Icons.star_border_rounded,
    Icons.local_cafe_outlined,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    const cell = 64.0;
    final glyphs = [
      for (final icon in _icons)
        TextPainter(
          text: TextSpan(
            text: String.fromCharCode(icon.codePoint),
            style: TextStyle(
              fontFamily: icon.fontFamily,
              package: icon.fontPackage,
              fontSize: 22,
              color: const Color(0x0D000000),
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout(),
    ];
    canvas.clipRect(Offset.zero & size);
    var row = 0;
    for (var y = 8.0; y < size.height; y += cell, row++) {
      for (var i = 0; i * cell < size.width + cell; i++) {
        final glyph = glyphs[(i + row * 3) % glyphs.length];
        final x = i * cell + (row.isOdd ? cell / 2 : 0) - 8;
        canvas.save();
        canvas.translate(x + 11, y + 11);
        canvas.rotate((i + row).isEven ? -0.25 : 0.25);
        glyph.paint(canvas, const Offset(-11, -11));
        canvas.restore();
      }
    }
    for (final glyph in glyphs) {
      glyph.dispose();
    }
  }

  @override
  bool shouldRepaint(_DoodlePainter old) => false;
}
