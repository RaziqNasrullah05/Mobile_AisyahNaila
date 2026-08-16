import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/data/models/product_model.dart';
import 'package:myshop/app/modules/auth/controllers/auth_controller.dart';
import 'package:myshop/app/modules/product/controllers/product_controller.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/utils/currency_util.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_feedback.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_scaffold.dart';
import 'package:myshop/core/widgets/kawaii_surface.dart';

class ProductDetailView extends StatelessWidget {
  const ProductDetailView({super.key});

  @override
  Widget build(BuildContext context) {
    final authController = Get.find<AuthController>();
    final productController = Get.find<ProductController>();

    if (!authController.isLoggedIn) {
      return KawaiiScaffold(
        title: 'Detail Produk',
        emoji: '🔒',
        body: KawaiiEmpty(
          title: 'Khusus member~',
          message: 'Login dulu untuk melihat detail produk ini.',
          mood: MascotMood.wink,
          action: KawaiiButton(
            label: 'Login',
            emoji: '🎀',
            expanded: false,
            onPressed: () => Get.toNamed(Routes.login),
          ),
        ),
      );
    }

    final product = Get.arguments as ProductModel;
    final category = productController.categories.firstWhereOrNull(
      (c) => c.id == product.categoryId,
    );
    final hasImage =
        product.image != null && File(product.image!).existsSync();

    return KawaiiScaffold(
      title: product.name,
      emoji: '🧸',
      actions: [
        // Ganti gambar/edit produk hanya lewat Form Edit Produk (admin).
        if (authController.isAdmin)
          KawaiiIconButton(
            icon: Icons.edit_rounded,
            tooltip: 'Edit Produk',
            onTap: () {
              productController.setFormForEdit(product);
              Get.toNamed(Routes.product);
            },
          ),
      ],
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Foto produk dalam bingkai membulat ---
            PopIn(
              from: 0.92,
              child: Container(
                height: 290,
                width: double.infinity,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.xl),
                  border: Border.all(color: Colors.white, width: 6),
                  boxShadow: AppShadows.lifted,
                ),
                clipBehavior: Clip.antiAlias,
                child: hasImage
                    ? Image.file(File(product.image!), fit: BoxFit.cover)
                    : Container(
                        color: AppColors.primaryTint,
                        alignment: Alignment.center,
                        child: const KawaiiMascot(
                          size: 120,
                          mood: MascotMood.sleepy,
                        ),
                      ),
              ),
            ),
            const SizedBox(height: 20),

            FadeSlideIn(
              delay: const Duration(milliseconds: 100),
              child: Row(
                children: [
                  KawaiiBadge(
                    label: category?.name ?? 'Tanpa kategori',
                    emoji: '🍡',
                    color: AppColors.lavender,
                  ),
                  const SizedBox(width: 8),
                  KawaiiBadge(
                    label: product.stock > 0
                        ? 'Stok ${product.stock}'
                        : 'Stok habis',
                    emoji: product.stock > 0 ? '📦' : '😢',
                    color: product.stock > 0
                        ? AppColors.mint
                        : AppColors.danger,
                  ),
                  const Spacer(),
                  KawaiiRating(value: product.rating, size: 14),
                ],
              ),
            ),
            const SizedBox(height: 12),

            FadeSlideIn(
              delay: const Duration(milliseconds: 160),
              child: Text(
                product.name,
                style: const TextStyle(
                  fontFamily: AppTheme.fontDisplay,
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(height: 10),

            // --- Harga ---
            FadeSlideIn(
              delay: const Duration(milliseconds: 210),
              child: Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: AppColors.primaryGradient,
                  ),
                  borderRadius: AppRadius.rPill,
                  boxShadow: AppShadows.soft,
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Text('💸', style: TextStyle(fontSize: 16)),
                    const SizedBox(width: 8),
                    Text(
                      CurrencyUtil.formatRupiah(product.price),
                      style: const TextStyle(
                        fontFamily: AppTheme.fontDisplay,
                        fontSize: 21,
                        fontWeight: FontWeight.w800,
                        color: Colors.white,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 24),

            const KawaiiSectionTitle(title: 'Deskripsi', emoji: '📝'),
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 260),
              child: KawaiiCard(
                child: Text(
                  product.description.isEmpty
                      ? 'Penjual belum menuliskan deskripsi untuk produk ini.'
                      : product.description,
                  style: TextStyle(
                    fontFamily: AppTheme.fontBody,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                    height: 1.55,
                    color: product.description.isEmpty
                        ? AppColors.textFaint
                        : AppColors.text,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
