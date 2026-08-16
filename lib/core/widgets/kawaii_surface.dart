import 'package:flutter/material.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';

/// Kartu putih bersudut sangat membulat dengan bayangan pink lembut.
/// Pengganti [Card] bawaan (yang sudutnya kecil & bayangannya abu-abu).
class KawaiiCard extends StatelessWidget {
  const KawaiiCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.margin,
    this.radius = AppRadius.lg,
    this.color = Colors.white,
    this.bordered = true,
    this.shadow = true,
    this.clip = false,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final EdgeInsetsGeometry? margin;
  final double radius;
  final Color color;
  final bool bordered;
  final bool shadow;

  /// Aktifkan bila isi kartu berupa gambar yang harus ikut terpotong
  /// mengikuti sudut membulat.
  final bool clip;

  @override
  Widget build(BuildContext context) {
    return Container(
      margin: margin,
      padding: clip ? null : padding,
      clipBehavior: clip ? Clip.antiAlias : Clip.none,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(radius),
        border: bordered
            ? Border.all(color: AppColors.border, width: 1.4)
            : null,
        boxShadow: shadow ? AppShadows.soft : null,
      ),
      child: child,
    );
  }
}

/// Judul bagian: emoji + teks tebal + garis pendek dekoratif.
class KawaiiSectionTitle extends StatelessWidget {
  const KawaiiSectionTitle({
    super.key,
    required this.title,
    this.emoji,
    this.trailing,
  });

  final String title;
  final String? emoji;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        if (emoji != null) ...[
          Text(emoji!, style: const TextStyle(fontSize: 17)),
          const SizedBox(width: 7),
        ],
        Text(title, style: Theme.of(context).textTheme.titleMedium),
        const SizedBox(width: 10),
        Expanded(
          child: Container(
            height: 3,
            decoration: BoxDecoration(
              borderRadius: AppRadius.rPill,
              gradient: LinearGradient(
                colors: [
                  AppColors.primarySoft,
                  AppColors.primarySoft.withValues(alpha: 0),
                ],
              ),
            ),
          ),
        ),
        if (trailing != null) ...[const SizedBox(width: 8), trailing!],
      ],
    );
  }
}

/// Label kecil berbentuk kapsul (kategori, status, jumlah stok).
class KawaiiBadge extends StatelessWidget {
  const KawaiiBadge({
    super.key,
    required this.label,
    this.color = AppColors.primary,
    this.emoji,
    this.dense = false,
  });

  final String label;
  final Color color;
  final String? emoji;
  final bool dense;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: EdgeInsets.symmetric(
        horizontal: dense ? 8 : 11,
        vertical: dense ? 3 : 5,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.16),
        borderRadius: AppRadius.rPill,
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          if (emoji != null) ...[
            Text(emoji!, style: TextStyle(fontSize: dense ? 10 : 11.5)),
            const SizedBox(width: 4),
          ],
          Text(
            label,
            style: TextStyle(
              fontFamily: AppTheme.fontBody,
              fontSize: dense ? 10.5 : 12,
              fontWeight: FontWeight.w700,
              color: Color.alphaBlend(
                color.withValues(alpha: 0.85),
                AppColors.text,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

/// Bintang rating bergaya kawaii (bintang gemuk + angka).
class KawaiiRating extends StatelessWidget {
  const KawaiiRating({super.key, required this.value, this.size = 13});

  final double value;
  final double size;

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Icon(Icons.star_rounded, size: size + 4, color: AppColors.star),
        const SizedBox(width: 3),
        Text(
          value.toStringAsFixed(1),
          style: TextStyle(
            fontFamily: AppTheme.fontBody,
            fontSize: size,
            fontWeight: FontWeight.w700,
            color: AppColors.textSoft,
          ),
        ),
      ],
    );
  }
}
