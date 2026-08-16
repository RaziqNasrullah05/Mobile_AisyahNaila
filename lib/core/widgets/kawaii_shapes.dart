import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Bentuk-bentuk dasar bertema kawaii yang dipakai ulang oleh maskot,
/// dekorasi latar, dan ikon rating.
///
/// Semuanya digambar sebagai [Path] murni (bukan file gambar/SVG) supaya
/// tidak menambah aset atau dependency, bebas diwarnai, dan tetap tajam
/// di semua kerapatan layar.
class KawaiiShapes {
  KawaiiShapes._();

  /// Hati klasik, berada di dalam kotak [size] x [size] dengan titik
  /// awal di pojok kiri-atas [origin].
  static Path heart(Offset origin, double size) {
    final w = size;
    final h = size;
    final x = origin.dx;
    final y = origin.dy;
    return Path()
      ..moveTo(x + w * 0.5, y + h * 0.97)
      ..cubicTo(
        x + w * 0.16, y + h * 0.70,
        x, y + h * 0.44,
        x, y + h * 0.31,
      )
      ..cubicTo(
        x, y + h * 0.09,
        x + w * 0.30, y + h * 0.00,
        x + w * 0.50, y + h * 0.20,
      )
      ..cubicTo(
        x + w * 0.70, y + h * 0.00,
        x + w, y + h * 0.09,
        x + w, y + h * 0.31,
      )
      ..cubicTo(
        x + w, y + h * 0.44,
        x + w * 0.84, y + h * 0.70,
        x + w * 0.5, y + h * 0.97,
      )
      ..close();
  }

  /// Kilau/sparkle empat sudut (bentuk bintang cekung) — dipakai untuk
  /// taburan latar dan aksen "✨" tanpa bergantung pada font emoji.
  static Path sparkle(Offset center, double radius) {
    final r = radius;
    final k = radius * 0.24; // makin kecil = makin ramping & runcing
    return Path()
      ..moveTo(center.dx, center.dy - r)
      ..quadraticBezierTo(center.dx + k, center.dy - k, center.dx + r, center.dy)
      ..quadraticBezierTo(center.dx + k, center.dy + k, center.dx, center.dy + r)
      ..quadraticBezierTo(center.dx - k, center.dy + k, center.dx - r, center.dy)
      ..quadraticBezierTo(center.dx - k, center.dy - k, center.dx, center.dy - r)
      ..close();
  }

  /// Bintang lima sudut untuk rating.
  static Path star(Offset center, double radius) {
    final path = Path();
    const points = 5;
    final inner = radius * 0.46;
    for (var i = 0; i < points * 2; i++) {
      final r = i.isEven ? radius : inner;
      final angle = (math.pi / points) * i - math.pi / 2;
      final p = Offset(
        center.dx + r * math.cos(angle),
        center.dy + r * math.sin(angle),
      );
      if (i == 0) {
        path.moveTo(p.dx, p.dy);
      } else {
        path.lineTo(p.dx, p.dy);
      }
    }
    return path..close();
  }

  /// Menggambar [path] sebagai bentuk dengan sudut membulat.
  ///
  /// Triknya: path yang sama digambar dua kali — sekali diisi, sekali
  /// di-stroke dengan [StrokeJoin.round]. Stroke yang melebar keluar
  /// otomatis menumpulkan setiap sudut tajam, jadi segitiga (telinga,
  /// pita) langsung terasa empuk tanpa perlu menghitung kurva sudut
  /// satu per satu.
  static void drawSoft(
    Canvas canvas,
    Path path,
    Color color, {
    double softness = 6,
  }) {
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill
      ..isAntiAlias = true;
    final round = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = softness
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;
    canvas.drawPath(path, fill);
    canvas.drawPath(path, round);
  }
}
