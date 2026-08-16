import 'package:flutter/material.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';

/// Tombol utama Cutie Shop: kapsul penuh, isi gradient pink, bayangan
/// berwarna, dan respons tekan "mengempis" ([Bouncy]).
///
/// Sengaja tidak memakai ElevatedButton supaya tidak terikat ripple abu-abu
/// & sudut kecil khas Material.
class KawaiiButton extends StatelessWidget {
  const KawaiiButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.emoji,
    this.loading = false,
    this.expanded = true,
    this.colors = AppColors.primaryGradient,
    this.height = 54,
  });

  /// Varian bahaya (hapus/logout) — tetap pastel, tidak merah menyala.
  const KawaiiButton.danger({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.emoji,
    this.loading = false,
    this.expanded = true,
    this.height = 54,
  }) : colors = const [Color(0xFFFF9AA6), Color(0xFFFF6E82)];

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? emoji;
  final bool loading;
  final bool expanded;
  final List<Color> colors;
  final double height;

  @override
  Widget build(BuildContext context) {
    final disabled = onPressed == null || loading;

    final content = loading
        ? const SizedBox(
            width: 20,
            height: 20,
            child: CircularProgressIndicator(
              strokeWidth: 2.4,
              valueColor: AlwaysStoppedAnimation(Colors.white),
            ),
          )
        : Row(
            mainAxisSize: MainAxisSize.min,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              if (emoji != null) ...[
                Text(emoji!, style: const TextStyle(fontSize: 17)),
                const SizedBox(width: 8),
              ] else if (icon != null) ...[
                Icon(icon, size: 19, color: Colors.white),
                const SizedBox(width: 8),
              ],
              Flexible(
                child: Text(
                  label,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(
                    fontFamily: AppTheme.fontBody,
                    fontSize: 15.5,
                    fontWeight: FontWeight.w700,
                    color: Colors.white,
                    letterSpacing: 0.2,
                  ),
                ),
              ),
            ],
          );

    return Bouncy(
      onTap: disabled ? null : onPressed,
      enabled: !disabled,
      child: AnimatedOpacity(
        opacity: disabled ? 0.55 : 1,
        duration: const Duration(milliseconds: 180),
        child: Container(
          height: height,
          width: expanded ? double.infinity : null,
          padding: expanded ? null : const EdgeInsets.symmetric(horizontal: 26),
          alignment: Alignment.center,
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: colors,
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: AppRadius.rPill,
            boxShadow: disabled ? null : AppShadows.lifted,
          ),
          child: content,
        ),
      ),
    );
  }
}

/// Tombol sekunder: latar putih, garis tepi pink lembut.
class KawaiiGhostButton extends StatelessWidget {
  const KawaiiGhostButton({
    super.key,
    required this.label,
    this.onPressed,
    this.icon,
    this.emoji,
    this.expanded = true,
    this.height = 54,
    this.color = AppColors.primaryDeep,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final String? emoji;
  final bool expanded;
  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onPressed,
      enabled: onPressed != null,
      child: Container(
        height: height,
        width: expanded ? double.infinity : null,
        padding: expanded ? null : const EdgeInsets.symmetric(horizontal: 24),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.rPill,
          border: Border.all(color: AppColors.border, width: 1.6),
          boxShadow: AppShadows.tiny,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (emoji != null) ...[
              Text(emoji!, style: const TextStyle(fontSize: 16)),
              const SizedBox(width: 8),
            ] else if (icon != null) ...[
              Icon(icon, size: 18, color: color),
              const SizedBox(width: 8),
            ],
            Flexible(
              child: Text(
                label,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: AppTheme.fontBody,
                  fontSize: 15,
                  fontWeight: FontWeight.w700,
                  color: color,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// Tombol ikon bulat lembut (dipakai di AppBar & aksi kecil).
class KawaiiIconButton extends StatelessWidget {
  const KawaiiIconButton({
    super.key,
    required this.icon,
    this.onTap,
    this.tooltip,
    this.size = 42,
    this.background = Colors.white,
    this.iconColor = AppColors.primaryDeep,
    this.badge = false,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String? tooltip;
  final double size;
  final Color background;
  final Color iconColor;

  /// Titik kecil di pojok, mis. menandai status login aktif.
  final bool badge;

  @override
  Widget build(BuildContext context) {
    Widget button = Bouncy(
      onTap: onTap,
      scale: 0.88,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          color: background,
          shape: BoxShape.circle,
          boxShadow: AppShadows.tiny,
        ),
        child: Stack(
          alignment: Alignment.center,
          children: [
            Icon(icon, size: size * 0.48, color: iconColor),
            if (badge)
              Positioned(
                top: size * 0.20,
                right: size * 0.20,
                child: Container(
                  width: size * 0.17,
                  height: size * 0.17,
                  decoration: const BoxDecoration(
                    color: AppColors.mint,
                    shape: BoxShape.circle,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
    if (tooltip != null) {
      button = Tooltip(message: tooltip!, child: button);
    }
    return button;
  }
}
