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
}

/// Draws one [PaperIcons] path with a weight-2 stroke. Size and colour come
/// from the surrounding [IconTheme] unless given.
class PaperIcon extends StatelessWidget {
  const PaperIcon(this.data, {super.key, this.size, this.color});

  final String data;
  final double? size;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final theme = IconTheme.of(context);
    final side = size ?? theme.size ?? 22;
    return SizedBox.square(
      dimension: side,
      child: CustomPaint(
        painter: _PaperIconPainter(data, color ?? theme.color ?? Colors.black),
      ),
    );
  }
}

class _PaperIconPainter extends CustomPainter {
  _PaperIconPainter(this.data, this.color);

  final String data;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.scale(size.width / 24, size.height / 24);
    canvas.drawPath(
      parsePaperPath(data),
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
      old.data != data || old.color != color;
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
