import 'package:material_ui/material_ui.dart';

/// Stroke icons taken from the redesign mockups (24×24 SVG path data).
abstract final class PaperIcons {
  static const String home = 'M3 11l9-7 9 7v9h-6v-6H9v6H3z';
  static const String explore =
      'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM15.5 8.5l-2 5-5 2 2-5z';
  static const String search =
      'M11 4a7 7 0 1 0 0 14 7 7 0 0 0 0-14zM20 20l-3.5-3.5';
  static const String saved = 'M6 3h12v18l-6-4-6 4z';
  static const String settings =
      'M4 7h10M18 7h2M4 17h4M12 17h8M14 4v6M8 14v6';
  static const String chevronRight = 'M9 6l6 6-6 6';
  static const String play = 'M7 4l13 8-13 8z';
  static const String pause = 'M5 4h5v16H5zM14 4h5v16h-5z';
  static const String close = 'M6 6l12 12M18 6L6 18';
  static const String share =
      'M12 3v12M7 8l5-5 5 5M5 14v5a2 2 0 0 0 2 2h10a2 2 0 0 0 2-2v-5';
  static const String expand = 'M4 9V4h5M20 9V4h-5M4 15v5h5M20 15v5h-5';
  static const String chevronLeft = 'M15 6l-6 6 6 6';
  static const String arrowRight = 'M5 12h14M13 6l6 6-6 6';
  static const String checkCircle =
      'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM8 12.5l2.5 2.5L16 9.5';
  static const String question =
      'M12 3a9 9 0 1 0 0 18 9 9 0 0 0 0-18zM9.5 9.5a2.5 2.5 0 1 1 3.5 2.3L12 12.8v1.2M12 17v.01';
  static const String headphones =
      'M4 15v-3a8 8 0 0 1 16 0v3M3 15.5a1.5 1.5 0 0 1 1.5-1.5H7v6H4.5A1.5 1.5 0 0 1 3 18.5z'
      'M21 15.5a1.5 1.5 0 0 0-1.5-1.5H17v6h2.5a1.5 1.5 0 0 0 1.5-1.5z';
}

/// Draws one [PaperIcons] path with a weight-2 stroke. Size and colour come
/// from the surrounding [IconTheme] unless given.
class PaperIcon extends StatelessWidget {
  const PaperIcon(this.data, {super.key, this.size, this.color, this.filled = false});

  final String data;
  final bool filled;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 22;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _PaperIconPainter(data, color ?? theme.color ?? Colors.black, filled),
      ),
    );
  }
}

class _PaperIconPainter extends CustomPainter {
  _PaperIconPainter(this.data, this.color, this.filled);

  final String data;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    final path = parsePaperPath(data);
    if (filled) canvas.drawPath(path, Paint()..color = color);
    canvas.drawPath(
      path,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round
        ..color = color,
    );
  }

  @override
  bool shouldRepaint(_PaperIconPainter old) =>
      old.data != data || old.color != color || old.filled != filled;
}

/// Parses the SVG path commands the icons use: M, L, H, V, A and Z, in
/// absolute and relative form.
@visibleForTesting
Path parsePaperPath(String data) {
  final tokens = RegExp(r'[MmLlHhVvAaZz]|-?(?:\d+\.?\d*|\.\d+)')
      .allMatches(data)
      .map((m) => m[0]!)
      .toList();
  final path = Path();
  var i = 0;
  var command = '';
  var current = Offset.zero;
  var start = Offset.zero;
  double next() => double.parse(tokens[i++]);

  while (i < tokens.length) {
    if (RegExp(r'[A-Za-z]').hasMatch(tokens[i])) command = tokens[i++];
    final relative = command == command.toLowerCase();
    final origin = relative ? current : Offset.zero;
    switch (command.toUpperCase()) {
      case 'M':
        current = origin + Offset(next(), next());
        start = current;
        path.moveTo(current.dx, current.dy);
        // Further pairs after a move are lines.
        command = relative ? 'l' : 'L';
      case 'L':
        current = origin + Offset(next(), next());
        path.lineTo(current.dx, current.dy);
      case 'H':
        current = Offset(origin.dx + next(), current.dy);
        path.lineTo(current.dx, current.dy);
      case 'V':
        current = Offset(current.dx, origin.dy + next());
        path.lineTo(current.dx, current.dy);
      case 'A':
        final radius = Radius.elliptical(next(), next());
        final rotation = next();
        final largeArc = next() != 0;
        final clockwise = next() != 0;
        current = origin + Offset(next(), next());
        path.arcToPoint(
          current,
          radius: radius,
          rotation: rotation,
          largeArc: largeArc,
          clockwise: clockwise,
        );
      case 'Z':
        path.close();
        current = start;
    }
  }
  return path;
}
