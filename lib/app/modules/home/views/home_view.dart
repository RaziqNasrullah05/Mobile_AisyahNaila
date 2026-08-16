import 'dart:io';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/data/models/product_model.dart';
import 'package:myshop/app/modules/home/controllers/home_controller.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/utils/currency_util.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_chip.dart';
import 'package:myshop/core/widgets/kawaii_feedback.dart';
import 'package:myshop/core/widgets/kawaii_field.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_scaffold.dart';
import 'package:myshop/core/widgets/kawaii_surface.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    return KawaiiScaffold(
      showBack: false,
      titleWidget: const KawaiiLogo(mascotSize: 38, fontSize: 23),
      actions: [
        Obx(() {
          final loggedIn = controller.authController.isLoggedIn;
          return KawaiiIconButton(
            icon: loggedIn
                ? Icons.person_rounded
                : Icons.favorite_border_rounded,
            tooltip: loggedIn ? 'Akun' : 'Login',
            badge: loggedIn,
            onTap: () => Get.toNamed(loggedIn ? Routes.settings : Routes.login),
          );
        }),
      ],
      body: RefreshIndicator(
        color: AppColors.primary,
        backgroundColor: Colors.white,
        onRefresh: () async {
          await controller.productController.fetchProducts();
          await controller.categoryController.fetchCategories();
        },
        child: SingleChildScrollView(
          physics: const AlwaysScrollableScrollPhysics(),
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const _GreetingCard(),
              const SizedBox(height: 18),

              // --- SEARCH BAR ---
              // Guest (belum login) tetap melihat kolom pencarian, tapi
              // mengetuknya memicu dialog login, bukan langsung mengetik.
              Obx(
                () => FadeSlideIn(
                  delay: const Duration(milliseconds: 80),
                  child: KawaiiField(
                    controller: controller.productController.searchCtrl,
                    pill: true,
                    hint: 'Cari barang lucu...',
                    prefixIcon: Icons.search_rounded,
                    readOnly: !controller.authController.isLoggedIn,
                    onTap: () {
                      if (!controller.authController.isLoggedIn) {
                        controller.authController.ensureLoggedIn();
                      }
                    },
                    onChanged: controller.onSearchChanged,
                  ),
                ),
              ),
              const SizedBox(height: 22),

              // --- FILTER KATEGORI ---
              const KawaiiSectionTitle(title: 'Kategori', emoji: '🍡'),
              const SizedBox(height: 12),
              Obx(() {
                final cats = controller.categoryController.categories;
                final active =
                    controller.productController.activeCategoryId.value;
                return SizedBox(
                  height: 42,
                  child: ListView(
                    scrollDirection: Axis.horizontal,
                    padding: const EdgeInsets.only(right: 4),
                    children: [
                      Padding(
                        padding: const EdgeInsets.only(right: 9),
                        child: KawaiiChip(
                          label: 'Semua',
                          emoji: '✨',
                          selected: active == null,
                          onTap: () => controller.onCategoryTap(null),
                        ),
                      ),
                      for (var i = 0; i < cats.length; i++)
                        Padding(
                          padding: const EdgeInsets.only(right: 9),
                          child: KawaiiChip(
                            label: cats[i].name,
                            selected: active == cats[i].id,
                            accent: AppColors.pastelFor(i + 1),
                            onTap: () => controller.onCategoryTap(cats[i].id),
                          ),
                        ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 24),

              // --- KATALOG PRODUK (bebas di-scroll tanpa login) ---
              KawaiiSectionTitle(
                title: 'Katalog Produk',
                emoji: '🧸',
                trailing: Obx(
                  () => _CatalogViewToggle(
                    isGridView: controller.isGridView.value,
                    onChanged: (grid) {
                      if (controller.isGridView.value != grid) {
                        controller.toggleCatalogView();
                      }
                    },
                  ),
                ),
              ),
              const SizedBox(height: 12),
              Obx(() {
                if (controller.productController.isLoading.value) {
                  return const Padding(
                    padding: EdgeInsets.symmetric(vertical: 48),
                    child: Center(
                      child: KawaiiLoader(label: 'Menyiapkan etalase...'),
                    ),
                  );
                }
                final products = controller.productController.filteredProducts;
                if (products.isEmpty) {
                  return const KawaiiEmpty(
                    title: 'Etalasenya masih kosong',
                    message:
                        'Belum ada produk yang cocok. Coba ganti kata kunci '
                        'atau pilih kategori lain, ya!',
                  );
                }
                final isGrid = controller.isGridView.value;
                if (isGrid) {
                  return GridView.builder(
                    key: const ValueKey('catalog_grid'),
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    itemCount: products.length,
                    gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          childAspectRatio: 0.64,
                          crossAxisSpacing: 14,
                          mainAxisSpacing: 16,
                        ),
                    itemBuilder: (ctx, i) {
                      // Stagger dibatasi 8 item pertama: kalau tiap item
                      // diberi delay bertambah tanpa batas, produk ke-30
                      // baru muncul 2 detik kemudian -> terasa lemot.
                      final step = i < 8 ? i : 8;
                      return FadeSlideIn(
                        delay: Duration(milliseconds: 60 * step),
                        child: _ProductCard(
                          product: products[i],
                          onTap: () => controller.onProductTap(products[i]),
                        ),
                      );
                    },
                  );
                }
                return ListView.separated(
                  key: const ValueKey('catalog_list'),
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  itemCount: products.length,
                  separatorBuilder: (ctx, i) => const SizedBox(height: 12),
                  itemBuilder: (ctx, i) {
                    final step = i < 8 ? i : 8;
                    return FadeSlideIn(
                      delay: Duration(milliseconds: 60 * step),
                      child: _ProductListTile(
                        product: products[i],
                        onTap: () => controller.onProductTap(products[i]),
                      ),
                    );
                  },
                );
              }),
            ],
          ),
        ),
      ),
    );
  }
}

/// Kartu sapaan di paling atas Beranda — memberi "wajah" pada app
/// sebelum user melihat daftar produk.
class _GreetingCard extends StatelessWidget {
  const _GreetingCard();

  @override
  Widget build(BuildContext context) {
    final controller = Get.find<HomeController>();
    return PopIn(
      child: Container(
        padding: const EdgeInsets.fromLTRB(20, 18, 12, 18),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.xl),
          gradient: const LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: [Color(0xFFFFE1EE), Color(0xFFF3E6FF)],
          ),
          border: Border.all(color: Colors.white, width: 1.6),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            Expanded(
              child: Obx(() {
                final user = controller.authController.currentUser.value;
                final name = user?.username;
                return Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      name == null ? 'Halo, sobat imut!' : 'Halo, $name!',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        fontFamily: AppTheme.fontDisplay,
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.text,
                        height: 1.15,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      name == null
                          ? 'Lihat-lihat dulu, login kapan saja ya~'
                          : 'Ada barang gemas baru buat kamu hari ini',
                      style: const TextStyle(
                        fontFamily: AppTheme.fontBody,
                        fontSize: 13,
                        fontWeight: FontWeight.w500,
                        color: AppColors.textSoft,
                        height: 1.35,
                      ),
                    ),
                  ],
                );
              }),
            ),
            const SizedBox(width: 8),
            const KawaiiMascot(size: 82, mood: MascotMood.joy),
          ],
        ),
      ),
    );
  }
}

/// Toggle kecil untuk ganti tampilan katalog: grid (card) atau list.
class _CatalogViewToggle extends StatelessWidget {
  const _CatalogViewToggle({
    required this.isGridView,
    required this.onChanged,
  });

  final bool isGridView;
  final ValueChanged<bool> onChanged;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.all(3),
      decoration: BoxDecoration(
        color: AppColors.primaryTint,
        borderRadius: BorderRadius.circular(AppRadius.md),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          _ToggleButton(
            icon: Icons.grid_view_rounded,
            selected: isGridView,
            onTap: () => onChanged(true),
          ),
          _ToggleButton(
            icon: Icons.view_agenda_rounded,
            selected: !isGridView,
            onTap: () => onChanged(false),
          ),
        ],
      ),
    );
  }
}

class _ToggleButton extends StatelessWidget {
  const _ToggleButton({
    required this.icon,
    required this.selected,
    required this.onTap,
  });

  final IconData icon;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        curve: Curves.easeOut,
        padding: const EdgeInsets.all(7),
        decoration: BoxDecoration(
          color: selected ? Colors.white : Colors.transparent,
          borderRadius: BorderRadius.circular(AppRadius.sm),
          boxShadow: selected ? AppShadows.soft : null,
        ),
        child: Icon(
          icon,
          size: 18,
          color: selected ? AppColors.primaryDeep : AppColors.textSoft,
        ),
      ),
    );
  }
}

/// Tampilan katalog mode list: gambar kecil di kiri, info di kanan.
class _ProductListTile extends StatelessWidget {
  const _ProductListTile({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        product.image != null && File(product.image!).existsSync();

    return Bouncy(
      onTap: onTap,
      scale: 0.98,
      child: Container(
        padding: const EdgeInsets.all(10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border, width: 1.4),
          boxShadow: AppShadows.soft,
        ),
        child: Row(
          children: [
            // --- Gambar ---
            ClipRRect(
              borderRadius: BorderRadius.circular(AppRadius.md),
              child: SizedBox(
                width: 76,
                height: 76,
                child: Stack(
                  fit: StackFit.expand,
                  children: [
                    if (hasImage)
                      Image.file(File(product.image!), fit: BoxFit.cover)
                    else
                      Container(
                        color: AppColors.primaryTint,
                        alignment: Alignment.center,
                        child: const KawaiiMascot(
                          size: 44,
                          mood: MascotMood.sleepy,
                          floating: false,
                        ),
                      ),
                    if (product.stock <= 0)
                      const Positioned(
                        top: 4,
                        left: 4,
                        child: KawaiiBadge(
                          label: 'Habis',
                          emoji: '😢',
                          color: AppColors.danger,
                          dense: true,
                        ),
                      )
                    else if (product.stock <= 3)
                      Positioned(
                        top: 4,
                        left: 4,
                        child: KawaiiBadge(
                          label: 'Sisa ${product.stock}',
                          emoji: '🔥',
                          color: AppColors.peach,
                          dense: true,
                        ),
                      ),
                  ],
                ),
              ),
            ),
            const SizedBox(width: 12),
            // --- Info ---
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontDisplay,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    CurrencyUtil.formatRupiah(product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontDisplay,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 5),
                  KawaiiRating(value: product.rating),
                ],
              ),
            ),
            const SizedBox(width: 4),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textSoft,
            ),
          ],
        ),
      ),
    );
  }
}

class _ProductCard extends StatelessWidget {
  const _ProductCard({required this.product, required this.onTap});

  final ProductModel product;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final hasImage =
        product.image != null && File(product.image!).existsSync();

    return Bouncy(
      onTap: onTap,
      scale: 0.96,
      child: Container(
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: AppColors.border, width: 1.4),
          boxShadow: AppShadows.soft,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // --- Gambar ---
            Expanded(
              child: Padding(
                padding: const EdgeInsets.fromLTRB(8, 8, 8, 4),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: Stack(
                    fit: StackFit.expand,
                    children: [
                      if (hasImage)
                        Image.file(File(product.image!), fit: BoxFit.cover)
                      else
                        Container(
                          color: AppColors.primaryTint,
                          alignment: Alignment.center,
                          child: const KawaiiMascot(
                            size: 62,
                            mood: MascotMood.sleepy,
                            floating: false,
                          ),
                        ),
                      // Stok menipis ditandai badge, bukan angka polos —
                      // biar kesan "buruan diambil" tanpa teks panjang.
                      if (product.stock <= 0)
                        const Positioned(
                          top: 6,
                          left: 6,
                          child: KawaiiBadge(
                            label: 'Habis',
                            emoji: '😢',
                            color: AppColors.danger,
                            dense: true,
                          ),
                        )
                      else if (product.stock <= 3)
                        Positioned(
                          top: 6,
                          left: 6,
                          child: KawaiiBadge(
                            label: 'Sisa ${product.stock}',
                            emoji: '🔥',
                            color: AppColors.peach,
                            dense: true,
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ),
            // --- Info ---
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 4, 12, 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.name,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontDisplay,
                      fontSize: 15,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 3),
                  Text(
                    CurrencyUtil.formatRupiah(product.price),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontDisplay,
                      fontSize: 15.5,
                      fontWeight: FontWeight.w800,
                      color: AppColors.primaryDeep,
                    ),
                  ),
                  const SizedBox(height: 5),
                  KawaiiRating(value: product.rating),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}