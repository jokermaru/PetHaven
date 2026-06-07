import 'package:flutter/material.dart';

const Color _bubbleColor = Color(0xFFE5E7EB);
const Color _pawColor = Color(0x991F2937);

class TypingIndicator extends StatefulWidget {
  const TypingIndicator({super.key});

  @override
  State<TypingIndicator> createState() => _TypingIndicatorState();
}

class _TypingIndicatorState extends State<TypingIndicator>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 900),
    )..repeat();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Align(
      alignment: Alignment.centerLeft,
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: MediaQuery.sizeOf(context).width * 0.75,
        ),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: _bubbleColor.withValues(alpha: 0.72),
            borderRadius: const BorderRadius.only(
              topLeft: Radius.circular(16),
              topRight: Radius.circular(16),
              bottomLeft: Radius.circular(4),
              bottomRight: Radius.circular(16),
            ),
          ),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: List.generate(3, (index) {
                return AnimatedBuilder(
                  animation: _controller,
                  builder: (context, child) {
                    final phase = (_controller.value + (index * 0.2)) % 1.0;
                    final offsetY = phase < 0.5
                        ? -4 * (phase / 0.5)
                        : -4 * (1 - ((phase - 0.5) / 0.5));

                    return Transform.translate(
                      offset: Offset(0, offsetY),
                      child: child,
                    );
                  },
                  child: Padding(
                    padding: EdgeInsets.only(left: index == 0 ? 0 : 8),
                    child: const PawPrintIcon(
                      color: _pawColor,
                      size: 18,
                    ),
                  ),
                );
              }),
            ),
          ),
        ),
      ),
    );
  }
}

class PawPrintIcon extends StatelessWidget {
  const PawPrintIcon({
    required this.color,
    this.size = 18,
    super.key,
  });

  final Color color;
  final double size;

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size(size, size),
      painter: _PawPrintPainter(color: color),
    );
  }
}

class _PawPrintPainter extends CustomPainter {
  const _PawPrintPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;

    final center = Offset(size.width / 2, size.height / 2);

    canvas.save();
    canvas.translate(center.dx, center.dy);
    canvas.rotate(-0.72);
    canvas.translate(-center.dx, -center.dy);

    canvas.drawPath(_mainPadPath(size), paint);

    _drawToe(canvas, paint, size, 0.24, 0.30, 0.11, 0.14);
    _drawToe(canvas, paint, size, 0.39, 0.20, 0.10, 0.13);
    _drawToe(canvas, paint, size, 0.61, 0.20, 0.10, 0.13);
    _drawToe(canvas, paint, size, 0.76, 0.30, 0.11, 0.14);

    canvas.restore();
  }

  Path _mainPadPath(Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.7;
    final padW = w * 0.56;
    final padH = h * 0.34;

    final path = Path()
      ..moveTo(cx - padW * 0.42, cy - padH * 0.35)
      ..cubicTo(
        cx - padW * 0.48,
        cy - padH * 0.75,
        cx + padW * 0.48,
        cy - padH * 0.75,
        cx + padW * 0.42,
        cy - padH * 0.35,
      )
      ..cubicTo(
        cx + padW * 0.52,
        cy + padH * 0.15,
        cx + padW * 0.22,
        cy + padH * 0.55,
        cx,
        cy + padH * 0.38,
      )
      ..cubicTo(
        cx - padW * 0.22,
        cy + padH * 0.55,
        cx - padW * 0.52,
        cy + padH * 0.15,
        cx - padW * 0.42,
        cy - padH * 0.35,
      )
      ..close();

    return path;
  }

  void _drawToe(
    Canvas canvas,
    Paint paint,
    Size size,
    double xFactor,
    double yFactor,
    double widthFactor,
    double heightFactor,
  ) {
    final toe = Rect.fromCenter(
      center: Offset(size.width * xFactor, size.height * yFactor),
      width: size.width * widthFactor,
      height: size.height * heightFactor,
    );
    canvas.drawOval(toe, paint);
  }

  @override
  bool shouldRepaint(covariant _PawPrintPainter oldDelegate) {
    return oldDelegate.color != color;
  }
}
