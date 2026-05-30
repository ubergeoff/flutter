import 'package:flutter/material.dart';
import '../../core/theme/app_theme.dart';

class DiscoveryLogo extends StatelessWidget {
  const DiscoveryLogo({
    super.key,
    this.size = 48,
    this.color = Colors.white,
    this.showText = true,
  });

  final double size;
  final Color color;
  final bool showText;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        _LogoMark(size: size, color: color),
        if (showText) ...[
          const SizedBox(width: 10),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                'DISCOVERY',
                style: TextStyle(
                  color: color,
                  fontSize: size * 0.37,
                  fontWeight: FontWeight.w800,
                  letterSpacing: 2,
                ),
              ),
              Text(
                'LIFE',
                style: TextStyle(
                  color: color.withOpacity(0.75),
                  fontSize: size * 0.22,
                  fontWeight: FontWeight.w500,
                  letterSpacing: 3,
                ),
              ),
            ],
          ),
        ],
      ],
    );
  }
}

class _LogoMark extends StatelessWidget {
  const _LogoMark({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(painter: _DiscoveryPainter(color: color)),
    );
  }
}

class _DiscoveryPainter extends CustomPainter {
  const _DiscoveryPainter({required this.color});

  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    final cx = size.width / 2;
    final cy = size.height / 2;
    final r = size.width / 2;

    // Outer ring
    final ringPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = r * 0.12;
    canvas.drawCircle(Offset(cx, cy), r * 0.82, ringPaint);

    // Inner D-shape
    final path = Path();
    path.moveTo(cx - r * 0.18, cy - r * 0.42);
    path.lineTo(cx + r * 0.12, cy - r * 0.42);
    path.arcToPoint(
      Offset(cx + r * 0.12, cy + r * 0.42),
      radius: Radius.circular(r * 0.42),
      clockwise: true,
    );
    path.lineTo(cx - r * 0.18, cy + r * 0.42);
    path.close();
    canvas.drawPath(path, paint);
  }

  @override
  bool shouldRepaint(covariant _DiscoveryPainter oldDelegate) =>
      oldDelegate.color != color;
}
