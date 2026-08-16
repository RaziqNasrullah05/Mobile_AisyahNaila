import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_shapes.dart';

/// Latar belakang bertema: gradient pastel + gumpalan lembut + taburan
/// hati/sparkle yang melayang pelan.
///
/// Ini yang paling cepat menghapus kesan "Flutter bawaan": layar Material
/// standar hanya punya satu warna solid, sedangkan di sini setiap halaman
/// punya kedalaman dan gerak halus di belakang konten.
///
/// Catatan performa: seluruh taburan digambar oleh SATU CustomPainter yang
/// dijalankan SATU AnimationController — bukan puluhan widget beranimasi.
/// Posisinya juga dihitung dari seed tetap ([math.Random] dengan benih
/// konstan), jadi susunannya konsisten tiap kali halaman dibuka, tidak
/// acak-acakan tiap rebuild.
class KawaiiBackground extends StatefulWidget {
  const KawaiiBackground({
    super.key,
    required this.child,
    this.decorCount = 14,
    this.animate = true,
    this.opacity = 1.0,
  });

  final Widget child;
  final int decorCount;
  final bool animate;
  final double opacity;

  @override
  State<KawaiiBackground> createState() => _KawaiiBackgroundState();
}

class _KawaiiBackgroundState extends State<KawaiiBackground>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(seconds: 14),
  );

  late final List<_Decor> _decors = _buildDecors(widget.decorCount);

  @override
  void initState() {
    super.initState();
    if (widget.animate) _c.repeat();
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  static List<_Decor> _buildDecors(int count) {
    final rnd = math.Random(20260813); // benih tetap = tata letak konsisten
    const palette = [
      AppColors.primary,
      AppColors.lavender,
      AppColors.peach,
      AppColors.mint,
      AppColors.sky,
    ];
    return List.generate(count, (i) {
      return _Decor(
        dx: rnd.nextDouble(),
        dy: rnd.nextDouble(),
        size: 8 + rnd.nextDouble() * 16,
        phase: rnd.nextDouble(),
        drift: 10 + rnd.nextDouble() * 22,
        opacity: 0.10 + rnd.nextDouble() * 0.16,
        color: palette[rnd.nextInt(palette.length)],
        isHeart: rnd.nextBool(),
        spin: (rnd.nextDouble() - 0.5) * 0.5,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    return Stack(
      children: [
        // Lapis 1: gradient dasar.
        Positioned.fill(
          child: DecoratedBox(
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: AppColors.pageGradient,
              ),
            ),
          ),
        ),
        // Lapis 2: dua gumpalan besar (radial gradient, tanpa blur filter
        // yang mahal) untuk memberi kedalaman.
        Positioned(
          top: -120,
          right: -90,
          child: _Blob(size: 280, color: AppColors.primarySoft),
        ),
        Positioned(
          bottom: -140,
          left: -110,
          child: _Blob(size: 320, color: AppColors.lavender.withValues(alpha: 0.35)),
        ),
        // Lapis 3: taburan hati & sparkle melayang.
        Positioned.fill(
          child: IgnorePointer(
            child: RepaintBoundary(
              child: AnimatedBuilder(
                animation: _c,
                builder: (context, _) => CustomPaint(
                  painter: _DecorPainter(
                    decors: _decors,
                    t: _c.value,
                    globalOpacity: widget.opacity,
                  ),
                ),
              ),
            ),
          ),
        ),
        // Lapis 4: konten halaman.
        Positioned.fill(child: widget.child),
      ],
    );
  }
}

class _Blob extends StatelessWidget {
  const _Blob({required this.size, required this.color});

  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return IgnorePointer(
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          gradient: RadialGradient(
            colors: [color.withValues(alpha: 0.55), color.withValues(alpha: 0.0)],
          ),
        ),
      ),
    );
  }
}

class _Decor {
  const _Decor({
    required this.dx,
    required this.dy,
    required this.size,
    required this.phase,
    required this.drift,
    required this.opacity,
    required this.color,
    required this.isHeart,
    required this.spin,
  });

  final double dx;
  final double dy;
  final double size;
  final double phase;
  final double drift;
  final double opacity;
  final Color color;
  final bool isHeart;
  final double spin;
}

class _DecorPainter extends CustomPainter {
  _DecorPainter({
    required this.decors,
    required this.t,
    required this.globalOpacity,
  });

  final List<_Decor> decors;
  final double t;
  final double globalOpacity;

  @override
  void paint(Canvas canvas, Size size) {
    for (final d in decors) {
      final cycle = (t + d.phase) * 2 * math.pi;
      final y = d.dy * size.height + math.sin(cycle) * d.drift;
      final x = d.dx * size.width + math.cos(cycle * 0.6) * (d.drift * 0.4);
      final paint = Paint()
        ..color = d.color.withValues(alpha: d.opacity * globalOpacity)
        ..isAntiAlias = true;

      canvas.save();
      canvas.translate(x, y);
      canvas.rotate(math.sin(cycle) * d.spin);
      if (d.isHeart) {
        canvas.drawPath(
          KawaiiShapes.heart(Offset(-d.size / 2, -d.size / 2), d.size),
          paint,
        );
      } else {
        canvas.drawPath(KawaiiShapes.sparkle(Offset.zero, d.size * 0.6), paint);
      }
      canvas.restore();
    }
  }

  @override
  bool shouldRepaint(covariant _DecorPainter old) =>
      old.t != t || old.globalOpacity != globalOpacity;
}
