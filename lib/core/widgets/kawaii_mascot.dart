import 'package:flutter/material.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_shapes.dart';

/// Ekspresi maskot. Dipakai untuk menyesuaikan nada tiap layar/notifikasi
/// (mis. [MascotMood.sad] untuk daftar kosong, [MascotMood.love] untuk
/// aksi berhasil).
enum MascotMood { happy, joy, wink, sad, sleepy, love, wow }

/// Maskot "Mochi" — kucing bulat berpita, ikon visual Cutie Shop.
///
/// Digambar penuh dengan CustomPainter, bukan file gambar. Konsekuensinya:
/// tidak ada aset PNG yang harus disiapkan per-resolusi, warnanya bisa
/// mengikuti palet, dan ukurannya bebas tanpa pecah.
class KawaiiMascot extends StatelessWidget {
  const KawaiiMascot({
    super.key,
    this.size = 96,
    this.mood = MascotMood.happy,
    this.color = AppColors.primarySoft,
    this.bowColor = AppColors.primary,
    this.floating = true,
  });

  final double size;
  final MascotMood mood;
  final Color color;
  final Color bowColor;

  /// Efek melayang naik-turun. Matikan di dalam daftar panjang supaya
  /// tidak ada puluhan AnimationController berjalan sekaligus.
  final bool floating;

  @override
  Widget build(BuildContext context) {
    final face = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _MascotPainter(mood: mood, body: color, bow: bowColor),
      ),
    );
    return floating ? Floaty(distance: size * 0.06, child: face) : face;
  }
}

class _MascotPainter extends CustomPainter {
  _MascotPainter({required this.mood, required this.body, required this.bow});

  final MascotMood mood;
  final Color body;
  final Color bow;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.shortestSide;
    final soft = s * 0.05;

    final ink = Paint()
      ..color = AppColors.text
      ..isAntiAlias = true;
    final line = Paint()
      ..color = AppColors.text
      ..style = PaintingStyle.stroke
      ..strokeWidth = s * 0.035
      ..strokeCap = StrokeCap.round
      ..isAntiAlias = true;

    // --- Telinga (digambar duluan supaya tertimpa kepala) ---
    _ear(canvas, s, soft, left: true);
    _ear(canvas, s, soft, left: false);

    // --- Kepala ---
    final head = Offset(s * 0.5, s * 0.56);
    canvas.drawCircle(head, s * 0.30, Paint()..color = body..isAntiAlias = true);

    // --- Pipi merona ---
    final blush = Paint()
      ..color = AppColors.primary.withValues(alpha: 0.45)
      ..isAntiAlias = true;
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.31, s * 0.645),
        width: s * 0.15,
        height: s * 0.10,
      ),
      blush,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(s * 0.69, s * 0.645),
        width: s * 0.15,
        height: s * 0.10,
      ),
      blush,
    );

    // --- Mata & mulut ---
    final leftEye = Offset(s * 0.385, s * 0.555);
    final rightEye = Offset(s * 0.615, s * 0.555);
    switch (mood) {
      case MascotMood.happy:
        _dotEye(canvas, s, leftEye, ink);
        _dotEye(canvas, s, rightEye, ink);
        _smile(canvas, s, line);
      case MascotMood.joy:
        _archEye(canvas, s, leftEye, line, up: true);
        _archEye(canvas, s, rightEye, line, up: true);
        _smile(canvas, s, line, wide: true);
      case MascotMood.wink:
        _dotEye(canvas, s, leftEye, ink);
        _archEye(canvas, s, rightEye, line, up: true);
        _smile(canvas, s, line);
      case MascotMood.sad:
        _archEye(canvas, s, leftEye, line, up: false);
        _archEye(canvas, s, rightEye, line, up: false);
        _frown(canvas, s, line);
      case MascotMood.sleepy:
        _archEye(canvas, s, leftEye, line, up: false);
        _archEye(canvas, s, rightEye, line, up: false);
        _smile(canvas, s, line);
      case MascotMood.love:
        _heartEye(canvas, s, leftEye);
        _heartEye(canvas, s, rightEye);
        _smile(canvas, s, line, wide: true);
      case MascotMood.wow:
        _dotEye(canvas, s, leftEye, ink, scale: 1.35);
        _dotEye(canvas, s, rightEye, ink, scale: 1.35);
        canvas.drawCircle(Offset(s * 0.5, s * 0.685), s * 0.035, line);
    }

    // --- Pita di telinga kanan ---
    _bow(canvas, s, Offset(s * 0.755, s * 0.235));
  }

  void _ear(Canvas canvas, double s, double soft, {required bool left}) {
    final dir = left ? -1.0 : 1.0;
    final a = Offset(s * (0.5 + dir * 0.255), s * 0.44);
    final b = Offset(s * (0.5 + dir * 0.055), s * 0.325);
    final tip = Offset(s * (0.5 + dir * 0.275), s * 0.185);

    final outer = Path()
      ..moveTo(a.dx, a.dy)
      ..lineTo(tip.dx, tip.dy)
      ..lineTo(b.dx, b.dy)
      ..close();
    KawaiiShapes.drawSoft(canvas, outer, body, softness: soft);

    // Bagian dalam telinga: segitiga yang sama, dikecilkan ke arah
    // pusatnya sendiri supaya tetap sebangun.
    final c = Offset((a.dx + b.dx + tip.dx) / 3, (a.dy + b.dy + tip.dy) / 3);
    Offset shrink(Offset p) => Offset.lerp(c, p, 0.55)!;
    final inner = Path()
      ..moveTo(shrink(a).dx, shrink(a).dy)
      ..lineTo(shrink(tip).dx, shrink(tip).dy)
      ..lineTo(shrink(b).dx, shrink(b).dy)
      ..close();
    KawaiiShapes.drawSoft(
      canvas,
      inner,
      Color.alphaBlend(AppColors.primary.withValues(alpha: 0.55), body),
      softness: soft * 0.6,
    );
  }

  void _bow(Canvas canvas, double s, Offset center) {
    final w = s * 0.085;
    final h = s * 0.075;
    final leftWing = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx - w, center.dy - h)
      ..lineTo(center.dx - w, center.dy + h)
      ..close();
    final rightWing = Path()
      ..moveTo(center.dx, center.dy)
      ..lineTo(center.dx + w, center.dy - h)
      ..lineTo(center.dx + w, center.dy + h)
      ..close();
    KawaiiShapes.drawSoft(canvas, leftWing, bow, softness: s * 0.035);
    KawaiiShapes.drawSoft(canvas, rightWing, bow, softness: s * 0.035);
    canvas.drawCircle(
      center,
      s * 0.033,
      Paint()..color = bow..isAntiAlias = true,
    );
  }

  void _dotEye(
    Canvas canvas,
    double s,
    Offset c,
    Paint ink, {
    double scale = 1,
  }) {
    final r = s * 0.042 * scale;
    canvas.drawCircle(c, r, ink);
    // Kilau kecil di kiri-atas -> mata terasa "berbinar", bukan titik mati.
    canvas.drawCircle(
      Offset(c.dx - r * 0.32, c.dy - r * 0.36),
      r * 0.34,
      Paint()..color = Colors.white..isAntiAlias = true,
    );
  }

  void _archEye(Canvas canvas, double s, Offset c, Paint line, {required bool up}) {
    final w = s * 0.055;
    final path = Path()..moveTo(c.dx - w, c.dy + (up ? w * 0.35 : -w * 0.35));
    path.quadraticBezierTo(
      c.dx,
      c.dy + (up ? -w * 0.85 : w * 0.85),
      c.dx + w,
      c.dy + (up ? w * 0.35 : -w * 0.35),
    );
    canvas.drawPath(path, line);
  }

  void _heartEye(Canvas canvas, double s, Offset c) {
    final size = s * 0.095;
    canvas.drawPath(
      KawaiiShapes.heart(Offset(c.dx - size / 2, c.dy - size / 2), size),
      Paint()..color = AppColors.primaryDeep..isAntiAlias = true,
    );
  }

  void _smile(Canvas canvas, double s, Paint line, {bool wide = false}) {
    final w = s * (wide ? 0.075 : 0.055);
    final drop = s * (wide ? 0.055 : 0.038);
    final y = s * 0.665;
    final path = Path()..moveTo(s * 0.5 - w, y);
    path.quadraticBezierTo(s * 0.5, y + drop, s * 0.5 + w, y);
    canvas.drawPath(path, line);
  }

  void _frown(Canvas canvas, double s, Paint line) {
    final w = s * 0.055;
    final y = s * 0.70;
    final path = Path()..moveTo(s * 0.5 - w, y);
    path.quadraticBezierTo(s * 0.5, y - s * 0.038, s * 0.5 + w, y);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(covariant _MascotPainter old) =>
      old.mood != mood || old.body != body || old.bow != bow;
}

/// Logo lengkap: maskot + wordmark "Cutie Shop".
class KawaiiLogo extends StatelessWidget {
  const KawaiiLogo({
    super.key,
    this.mascotSize = 40,
    this.fontSize = 24,
    this.showTagline = false,
  });

  final double mascotSize;
  final double fontSize;
  final bool showTagline;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        KawaiiMascot(size: mascotSize, mood: MascotMood.happy),
        SizedBox(width: mascotSize * 0.18),
        Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            _Wordmark(fontSize: fontSize),
            if (showTagline)
              Padding(
                padding: const EdgeInsets.only(top: 2),
                child: Text(
                  'belanja imut tiap hari',
                  style: Theme.of(context).textTheme.bodySmall?.copyWith(
                    color: AppColors.textSoft,
                    fontSize: fontSize * 0.42,
                  ),
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _Wordmark extends StatelessWidget {
  const _Wordmark({required this.fontSize});

  final double fontSize;

  @override
  Widget build(BuildContext context) {
    // Gradient diterapkan ke teks lewat ShaderMask supaya wordmark punya
    // kesan permen, bukan teks satu warna biasa.
    return ShaderMask(
      shaderCallback: (rect) => const LinearGradient(
        colors: [AppColors.primaryDeep, AppColors.lavender],
      ).createShader(rect),
      child: Text(
        'Cutie Shop',
        style: TextStyle(
          fontFamily: 'Baloo2',
          fontSize: fontSize,
          fontWeight: FontWeight.w800,
          color: Colors.white,
          letterSpacing: 0.3,
          height: 1.1,
        ),
      ),
    );
  }
}
