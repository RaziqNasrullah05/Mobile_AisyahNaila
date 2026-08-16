import 'dart:math' as math;
import 'package:flutter/material.dart';

/// Kumpulan animasi ringan khas Cutie Shop.
///
/// Sengaja ditulis pakai AnimationController/TweenAnimationBuilder bawaan
/// Flutter, TANPA package animasi pihak ketiga. Alasannya: app ini
/// offline-only dan dependency-nya sudah dijaga minimal (lihat CONTEXT.md),
/// jadi tidak perlu menambah paket hanya untuk efek visual yang bisa
/// dibuat dalam beberapa puluh baris.
///
/// Prinsip "light": semua durasi di bawah ~600ms, tidak ada animasi
/// berulang yang berat, dan animasi berulang (Floaty/Wobble/HeartBeat)
/// hanya menggerakkan Transform — tidak memicu rebuild subtree.

/// Muncul dengan fade + geser halus. Dipakai untuk elemen yang baru
/// masuk layar (kartu, item daftar, isi form).
///
/// [delay] dipakai untuk efek berurutan/stagger: item ke-i diberi
/// delay i * 60ms supaya daftar terasa "menetes" masuk, bukan muncul
/// serentak seperti ListView biasa.
class FadeSlideIn extends StatefulWidget {
  const FadeSlideIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 420),
    this.offsetY = 18,
    this.offsetX = 0,
    this.curve = Curves.easeOutCubic,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double offsetY;
  final double offsetX;
  final Curve curve;

  @override
  State<FadeSlideIn> createState() => _FadeSlideInState();
}

class _FadeSlideInState extends State<FadeSlideIn>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );
  late final Animation<double> _t = CurvedAnimation(
    parent: _c,
    curve: widget.curve,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      // Jangan pakai Future.delayed tanpa penjaga: kalau halaman ditutup
      // sebelum delay habis, controller sudah disposed saat forward()
      // dipanggil -> crash "used after being disposed".
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AnimatedBuilder(
      animation: _t,
      child: widget.child,
      builder: (context, child) {
        return Opacity(
          opacity: _t.value.clamp(0.0, 1.0),
          child: Transform.translate(
            offset: Offset(
              widget.offsetX * (1 - _t.value),
              widget.offsetY * (1 - _t.value),
            ),
            child: child,
          ),
        );
      },
    );
  }
}

/// Muncul dengan efek "pop" memantul. Untuk elemen hero: maskot,
/// judul besar, isi dialog, ikon sukses.
class PopIn extends StatefulWidget {
  const PopIn({
    super.key,
    required this.child,
    this.delay = Duration.zero,
    this.duration = const Duration(milliseconds: 520),
    this.from = 0.75,
  });

  final Widget child;
  final Duration delay;
  final Duration duration;
  final double from;

  @override
  State<PopIn> createState() => _PopInState();
}

class _PopInState extends State<PopIn> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  );

  @override
  void initState() {
    super.initState();
    if (widget.delay == Duration.zero) {
      _c.forward();
    } else {
      Future<void>.delayed(widget.delay, () {
        if (mounted) _c.forward();
      });
    }
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // easeOutBack = sedikit melewati ukuran akhir lalu balik -> kesan
    // "boing" yang lucu tanpa jadi lebay seperti elasticOut.
    final scale = Tween<double>(begin: widget.from, end: 1.0).animate(
      CurvedAnimation(parent: _c, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(parent: _c, curve: Curves.easeOut);

    return AnimatedBuilder(
      animation: _c,
      child: widget.child,
      builder: (context, child) => Opacity(
        opacity: fade.value.clamp(0.0, 1.0),
        child: Transform.scale(scale: scale.value, child: child),
      ),
    );
  }
}

/// Pembungkus tap yang memberi respons "mengempis" saat ditekan.
///
/// Ini pengganti InkWell/ripple abu-abu Material yang bikin app terasa
/// generik. Feedback-nya taktil & cute, dan tetap menyediakan area tap
/// penuh lewat HitTestBehavior.opaque.
class Bouncy extends StatefulWidget {
  const Bouncy({
    super.key,
    required this.child,
    this.onTap,
    this.onLongPress,
    this.scale = 0.94,
    this.enabled = true,
  });

  final Widget child;
  final VoidCallback? onTap;
  final VoidCallback? onLongPress;
  final double scale;
  final bool enabled;

  @override
  State<Bouncy> createState() => _BouncyState();
}

class _BouncyState extends State<Bouncy> {
  bool _pressed = false;

  void _set(bool v) {
    if (!widget.enabled) return;
    if (_pressed != v && mounted) setState(() => _pressed = v);
  }

  @override
  Widget build(BuildContext context) {
    final active = widget.enabled && widget.onTap != null;
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTapDown: active ? (_) => _set(true) : null,
      onTapUp: active ? (_) => _set(false) : null,
      onTapCancel: active ? () => _set(false) : null,
      onTap: widget.enabled ? widget.onTap : null,
      onLongPress: widget.enabled ? widget.onLongPress : null,
      child: AnimatedScale(
        scale: _pressed ? widget.scale : 1.0,
        duration: const Duration(milliseconds: 120),
        curve: Curves.easeOut,
        child: widget.child,
      ),
    );
  }
}

/// Melayang naik-turun pelan. Untuk maskot & dekorasi latar.
class Floaty extends StatefulWidget {
  const Floaty({
    super.key,
    required this.child,
    this.distance = 6,
    this.duration = const Duration(milliseconds: 2200),
  });

  final Widget child;
  final double distance;
  final Duration duration;

  @override
  State<Floaty> createState() => _FloatyState();
}

class _FloatyState extends State<Floaty> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (context, child) => Transform.translate(
        offset: Offset(0, -widget.distance * t.value),
        child: child,
      ),
    );
  }
}

/// Goyang miring pelan kiri-kanan. Untuk pita/ikon kecil.
class Wobble extends StatefulWidget {
  const Wobble({
    super.key,
    required this.child,
    this.degrees = 6,
    this.duration = const Duration(milliseconds: 1800),
  });

  final Widget child;
  final double degrees;
  final Duration duration;

  @override
  State<Wobble> createState() => _WobbleState();
}

class _WobbleState extends State<Wobble> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final rad = widget.degrees * math.pi / 180;
    final t = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (context, child) => Transform.rotate(
        angle: -rad + (2 * rad * t.value),
        child: child,
      ),
    );
  }
}

/// Detak lembut (membesar-mengecil). Untuk logo & ikon hati.
class HeartBeat extends StatefulWidget {
  const HeartBeat({
    super.key,
    required this.child,
    this.amount = 0.06,
    this.duration = const Duration(milliseconds: 1400),
  });

  final Widget child;
  final double amount;
  final Duration duration;

  @override
  State<HeartBeat> createState() => _HeartBeatState();
}

class _HeartBeatState extends State<HeartBeat>
    with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(
    vsync: this,
    duration: widget.duration,
  )..repeat(reverse: true);

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final t = CurvedAnimation(parent: _c, curve: Curves.easeInOut);
    return AnimatedBuilder(
      animation: t,
      child: widget.child,
      builder: (context, child) =>
          Transform.scale(scale: 1 + (widget.amount * t.value), child: child),
    );
  }
}
