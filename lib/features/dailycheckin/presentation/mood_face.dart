import 'package:flutter/material.dart';
import 'package:serenia_app/features/dailycheckin/domain/mood.dart';
import 'package:serenia_app/features/dailycheckin/presentation/day_mark.dart';

class MoodFace extends StatelessWidget {
  final Mood _mood;
  final Color _color;
  final double _size;

  const new(this._mood, {super.key, required this._color, this._size = 36});

  @override
  Widget build(BuildContext context) {
    return CustomPaint(
      size: Size.square(_size),
      painter: _MoodFacePainter(mood: _mood, color: _color),
    );
  }
}

class _MoodFacePainter extends CustomPainter {
  final Mood _mood;
  final Color _color;

  const new({required this._mood, required this._color});

  @override
  void paint(Canvas canvas, Size size) {
    final double s = size.width;
    final Paint stroke = Paint()
      ..color = _color
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.08
      ..strokeCap = StrokeCap.round;
    final Paint fill = Paint()..color = _color;

    canvas.drawCircle(Offset(s * 0.34, s * 0.38), s * 0.07, fill);
    canvas.drawCircle(Offset(s * 0.66, s * 0.38), s * 0.07, fill);

    final Path mouth = Path();
    switch (_mood) {
      case Mood.veryWell:
        mouth
          ..moveTo(s * 0.28, s * 0.62)
          ..quadraticBezierTo(s * 0.5, s * 0.86, s * 0.72, s * 0.62);
      case Mood.soSo:
        mouth
          ..moveTo(s * 0.32, s * 0.68)
          ..lineTo(s * 0.68, s * 0.68);
      case Mood.notWell:
        mouth
          ..moveTo(s * 0.3, s * 0.76)
          ..quadraticBezierTo(s * 0.5, s * 0.56, s * 0.7, s * 0.76);
    }
    canvas.drawPath(mouth, stroke);
  }

  @override
  bool shouldRepaint(_MoodFacePainter oldDelegate) {
    return oldDelegate._mood != _mood || oldDelegate._color != _color;
  }
}

class DayBadge extends StatelessWidget {
  final DayMark _mark;
  final double _size;
  final bool _history;

  const new(this._mark, {super.key, this._size = 64, this._history = false});

  @override
  Widget build(BuildContext context) {
    final Color circle = _history ? _mark.historyCircle : _mark.circle;
    final Color face = _history ? _mark.historyFace : _mark.face;
    final Mood? mood = _mark.mood;
    return ExcludeSemantics(
      child: Container(
        width: _size,
        height: _size,
        alignment: Alignment.center,
        decoration: BoxDecoration(color: circle, shape: BoxShape.circle),
        child: mood != null
            ? MoodFace(mood, color: face, size: _size * 0.56)
            : Icon(
                _mark == DayMark.skipped
                    ? Icons.bedtime_outlined
                    : Icons.schedule_rounded,
                color: face,
                size: _size * 0.5,
              ),
      ),
    );
  }
}
