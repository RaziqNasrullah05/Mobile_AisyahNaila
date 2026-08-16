import 'dart:math' as math;
import 'package:flutter/material.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_shapes.dart';

/// Indikator loading: tiga hati memantul bergantian.
///
/// Menggantikan [CircularProgressIndicator] yang instan bikin app terasa
/// generik. Satu AnimationController menggerakkan ketiga hati sekaligus.
class KawaiiLoader extends StatefulWidget {
  const KawaiiLoader({super.key, this.label, this.size = 14});

  final String? label;
  final double size;

  @override
  State<KawaiiLoader> createState() => _KawaiiLoaderState();
}

class _KawaiiLoaderState extends State<KawaiiLoader>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: const Duration(milliseconds: 1100),
  )..repeat();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SizedBox(
          width: widget.size * 5,
          height: widget.size * 2.2,
          child: AnimatedBuilder(
            animation: _c,
            builder: (context, _) =>
                CustomPaint(painter: _LoaderPainter(_c.value, widget.size)),
          ),
        ),
        if (widget.label != null) ...[
          const SizedBox(height: 12),
          Text(
            widget.label!,
            style: const TextStyle(
              fontFamily: AppTheme.fontBody,
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: AppColors.textSoft,
            ),
          ),
        ],
      ],
    );
  }
}

class _LoaderPainter extends CustomPainter {
  _LoaderPainter(this.t, this.unit);

  final double t;
  final double unit;

  static const _colors = [
    AppColors.primary,
    AppColors.lavender,
    AppColors.peach,
  ];

  @override
  void paint(Canvas canvas, Size size) {
    final gap = unit * 1.6;
    final startX = size.width / 2 - gap;
    for (var i = 0; i < 3; i++) {
      // Fase digeser 0.18 putaran per hati -> efek gelombang berurutan.
      final phase = (t + i * 0.18) % 1.0;
      final lift = math.sin(phase * math.pi).clamp(0.0, 1.0);
      final scale = 0.72 + 0.28 * lift;
      final cx = startX + i * gap;
      final cy = size.height * 0.62 - lift * unit * 0.6;
      final s = unit * scale;
      canvas.drawPath(
        KawaiiShapes.heart(Offset(cx - s / 2, cy - s / 2), s),
        Paint()
          ..color = _colors[i].withValues(alpha: 0.55 + 0.45 * lift)
          ..isAntiAlias = true,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _LoaderPainter old) => old.t != t;
}

/// Tampilan "belum ada isinya" — maskot murung + pesan ramah + aksi opsional.
///
/// Jauh lebih ramah daripada teks polos "Belum ada produk" di tengah layar
/// kosong, dan sekaligus jadi tempat menaruh ajakan aksi.
class KawaiiEmpty extends StatelessWidget {
  const KawaiiEmpty({
    super.key,
    required this.title,
    this.message,
    this.mood = MascotMood.sad,
    this.action,
    this.compact = false,
  });

  final String title;
  final String? message;
  final MascotMood mood;
  final Widget? action;
  final bool compact;

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Padding(
        padding: EdgeInsets.symmetric(
          horizontal: 32,
          vertical: compact ? 24 : 48,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            PopIn(child: KawaiiMascot(size: compact ? 78 : 104, mood: mood)),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 120),
              child: Text(
                title,
                textAlign: TextAlign.center,
                style: Theme.of(context).textTheme.titleMedium,
              ),
            ),
            if (message != null) ...[
              const SizedBox(height: 6),
              FadeSlideIn(
                delay: const Duration(milliseconds: 200),
                child: Text(
                  message!,
                  textAlign: TextAlign.center,
                  style: Theme.of(context).textTheme.bodySmall,
                ),
              ),
            ],
            if (action != null) ...[
              const SizedBox(height: 20),
              FadeSlideIn(
                delay: const Duration(milliseconds: 280),
                child: action!,
              ),
            ],
          ],
        ),
      ),
    );
  }
}
