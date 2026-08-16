import 'package:flutter/material.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';

/// Chip filter kategori.
///
/// Beda dengan [ActionChip] bawaan yang tidak punya konsep "terpilih":
/// chip ini berubah jadi kapsul gradient + naik sedikit saat aktif,
/// sehingga filter yang sedang berjalan selalu terlihat jelas.
class KawaiiChip extends StatelessWidget {
  const KawaiiChip({
    super.key,
    required this.label,
    required this.selected,
    this.onTap,
    this.emoji,
    this.accent = AppColors.primary,
  });

  final String label;
  final bool selected;
  final VoidCallback? onTap;
  final String? emoji;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onTap,
      scale: 0.92,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 220),
        curve: Curves.easeOut,
        padding: const EdgeInsets.symmetric(horizontal: 15, vertical: 9),
        decoration: BoxDecoration(
          gradient: selected
              ? LinearGradient(
                  colors: [accent, Color.alphaBlend(
                    Colors.black.withValues(alpha: 0.10),
                    accent,
                  )],
                )
              : null,
          color: selected ? null : Colors.white,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? Colors.transparent : AppColors.border,
            width: 1.4,
          ),
          boxShadow: selected
              ? [
                  BoxShadow(
                    color: accent.withValues(alpha: 0.38),
                    blurRadius: 14,
                    offset: const Offset(0, 6),
                  ),
                ]
              : AppShadows.tiny,
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            if (emoji != null) ...[
              Text(emoji!, style: const TextStyle(fontSize: 13)),
              const SizedBox(width: 6),
            ],
            Text(
              label,
              style: TextStyle(
                fontFamily: AppTheme.fontBody,
                fontSize: 13.5,
                fontWeight: FontWeight.w700,
                color: selected ? Colors.white : AppColors.textSoft,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
