import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/modules/product/controllers/product_controller.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/utils/currency_util.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_feedback.dart';
import 'package:myshop/core/widgets/kawaii_field.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_scaffold.dart';
import 'package:myshop/core/widgets/kawaii_surface.dart';

class ProductView extends GetView<ProductController> {
  const ProductView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.authController.isAdmin) {
        return const KawaiiScaffold(
          title: 'Kelola Produk',
          emoji: '🧸',
          body: KawaiiEmpty(
            title: 'Khusus Admin',
            message: 'Aktifkan mode Admin di halaman Pengaturan dulu ya.',
            mood: MascotMood.wow,
          ),
        );
      }

      // Jika dibuka dari alur "Lihat Produk" saat mencoba hapus kategori
      // yang masih terisi, langsung filter daftar produk sesuai kategori itu.
      final args = Get.arguments;
      if (args is int) {
        WidgetsBinding.instance.addPostFrameCallback((_) {
          controller.filterByCategory(args);
        });
      }

      return DefaultTabController(
        length: 2,
        child: KawaiiScaffold(
          title: 'Kelola Produk',
          emoji: '🧸',
          bottom: const KawaiiTabBar(tabs: ['Daftar', 'Form']),
          body: const TabBarView(children: [_ListTab(), _FormTab()]),
        ),
      );
    });
  }
}

class _ListTab extends StatelessWidget {
  const _ListTab();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: KawaiiLoader(label: 'Memuat produk...'));
      }
      final products = controller.filteredProducts;
      if (products.isEmpty) {
        return const KawaiiEmpty(
          title: 'Belum ada produk',
          message: 'Buka tab "Form" untuk menambahkan produk pertama kamu.',
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: products.length,
        itemBuilder: (ctx, i) {
          final p = products[i];
          final cat = controller.categories.firstWhereOrNull(
            (c) => c.id == p.categoryId,
          );
          final hasImage = p.image != null && File(p.image!).existsSync();

          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 50 * (i < 8 ? i : 8)),
              child: KawaiiCard(
                padding: const EdgeInsets.all(12),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    ClipRRect(
                      borderRadius: BorderRadius.circular(AppRadius.sm),
                      child: SizedBox(
                        width: 58,
                        height: 58,
                        child: hasImage
                            ? Image.file(File(p.image!), fit: BoxFit.cover)
                            : Container(
                                color: AppColors.primaryTint,
                                alignment: Alignment.center,
                                child: const KawaiiMascot(
                                  size: 46,
                                  mood: MascotMood.sleepy,
                                  floating: false,
                                ),
                              ),
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            p.name,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontDisplay,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 3),
                          Text(
                            CurrencyUtil.formatRupiah(p.price),
                            style: const TextStyle(
                              fontFamily: AppTheme.fontDisplay,
                              fontSize: 15,
                              fontWeight: FontWeight.w800,
                              color: AppColors.primaryDeep,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Wrap(
                            spacing: 6,
                            runSpacing: 6,
                            children: [
                              KawaiiBadge(
                                label: cat?.name ?? 'Tanpa kategori',
                                color: AppColors.lavender,
                                dense: true,
                              ),
                              KawaiiBadge(
                                label: 'Stok ${p.stock}',
                                color: p.stock > 0
                                    ? AppColors.mint
                                    : AppColors.danger,
                                dense: true,
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Column(
                      children: [
                        KawaiiIconButton(
                          icon: Icons.edit_rounded,
                          tooltip: 'Edit',
                          size: 36,
                          background: AppColors.primaryTint,
                          onTap: () {
                            controller.setFormForEdit(p);
                            DefaultTabController.of(ctx).animateTo(1);
                          },
                        ),
                        const SizedBox(height: 8),
                        KawaiiIconButton(
                          icon: Icons.delete_outline_rounded,
                          tooltip: 'Hapus',
                          size: 36,
                          background: const Color(0xFFFFECEE),
                          iconColor: AppColors.danger,
                          onTap: () => controller.confirmDeleteProduct(p),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
            ),
          );
        },
      );
    });
  }
}

class _FormTab extends StatelessWidget {
  const _FormTab();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<ProductController>();
    return Obx(() {
      final isEdit = controller.selectedProduct.value != null;
      final imagePath = controller.formImagePath.value;
      final picking = controller.isPickingImage.value;
      final hasImage = imagePath != null && File(imagePath).existsSync();

      return SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 36),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- GAMBAR PRODUK ---
            Bouncy(
              onTap: picking ? null : controller.pickImage,
              enabled: !picking,
              scale: 0.97,
              child: Container(
                height: 178,
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(AppRadius.lg),
                  border: Border.all(
                    color: hasImage ? Colors.white : AppColors.primarySoft,
                    width: hasImage ? 5 : 2,
                  ),
                  boxShadow: AppShadows.soft,
                ),
                clipBehavior: Clip.antiAlias,
                child: picking
                    ? const Center(
                        child: KawaiiLoader(label: 'Menyiapkan gambar...'),
                      )
                    : hasImage
                    ? Image.file(File(imagePath), fit: BoxFit.cover)
                    : const Center(
                        child: Column(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            KawaiiMascot(size: 74, mood: MascotMood.wow),
                            SizedBox(height: 6),
                            Text(
                              'Ketuk untuk pilih gambar',
                              style: TextStyle(
                                fontFamily: AppTheme.fontDisplay,
                                fontSize: 15,
                                fontWeight: FontWeight.w600,
                                color: AppColors.text,
                              ),
                            ),
                            SizedBox(height: 2),
                            Text(
                              'JPG, JPEG, PNG, WEBP · maks 2MB',
                              style: TextStyle(
                                fontFamily: AppTheme.fontBody,
                                fontSize: 11.5,
                                fontWeight: FontWeight.w500,
                                color: AppColors.textFaint,
                              ),
                            ),
                          ],
                        ),
                      ),
              ),
            ),
            if (hasImage && !picking) ...[
              const SizedBox(height: 8),
              Center(
                child: Text(
                  'Ketuk gambar untuk menggantinya',
                  style: TextStyle(
                    fontFamily: AppTheme.fontBody,
                    fontSize: 11.5,
                    fontWeight: FontWeight.w500,
                    color: AppColors.textFaint,
                  ),
                ),
              ),
            ],
            const SizedBox(height: 20),

            KawaiiDropdown<int>(
              label: 'Kategori',
              emoji: '🍡',
              hint: 'Pilih kategori',
              value: controller.selectedCategory.value?.id,
              items: controller.categories
                  .map(
                    (c) => DropdownMenuItem<int>(
                      value: c.id,
                      child: Text(c.name),
                    ),
                  )
                  .toList(),
              onChanged: (val) {
                controller.selectedCategory.value = controller.categories
                    .firstWhereOrNull((c) => c.id == val);
              },
            ),
            const SizedBox(height: 16),
            KawaiiField(
              controller: controller.nameCtrl,
              label: 'Nama Produk',
              emoji: '🏷️',
              hint: 'Contoh: Boneka Kelinci Mochi',
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: KawaiiField(
                    controller: controller.priceCtrl,
                    label: 'Harga (Rp)',
                    emoji: '💸',
                    hint: '0',
                    keyboardType: TextInputType.number,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: KawaiiField(
                    controller: controller.stockCtrl,
                    label: 'Stok',
                    emoji: '📦',
                    hint: '0',
                    keyboardType: TextInputType.number,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            KawaiiField(
              controller: controller.descriptionCtrl,
              label: 'Deskripsi',
              emoji: '📝',
              hint: 'Ceritakan kenapa produk ini gemas~',
              maxLines: 4,
            ),
            const SizedBox(height: 24),

            KawaiiButton(
              label: isEdit ? 'Simpan Perubahan' : 'Tambah Produk',
              emoji: isEdit ? '💾' : '➕',
              onPressed: isEdit
                  ? controller.updateProduct
                  : controller.addProduct,
            ),
            if (isEdit) ...[
              const SizedBox(height: 10),
              KawaiiGhostButton(
                label: 'Batal edit',
                emoji: '↩️',
                color: AppColors.textSoft,
                onPressed: controller.clearForm,
              ),
            ],
          ],
        ),
      );
    });
  }
}
