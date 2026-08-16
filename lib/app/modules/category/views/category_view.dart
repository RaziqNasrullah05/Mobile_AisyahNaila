import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/data/models/category_model.dart';
import 'package:myshop/app/modules/category/controllers/category_controller.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_feedback.dart';
import 'package:myshop/core/widgets/kawaii_field.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_scaffold.dart';
import 'package:myshop/core/widgets/kawaii_surface.dart';

class CategoryView extends GetView<CategoryController> {
  const CategoryView({super.key});

  @override
  Widget build(BuildContext context) {
    return Obx(() {
      if (!controller.authController.isAdmin) {
        return const KawaiiScaffold(
          title: 'Kelola Kategori',
          emoji: '🍡',
          body: KawaiiEmpty(
            title: 'Khusus Admin',
            message: 'Aktifkan mode Admin di halaman Pengaturan dulu ya.',
            mood: MascotMood.wow,
          ),
        );
      }
      return DefaultTabController(
        length: 2,
        child: KawaiiScaffold(
          title: 'Kelola Kategori',
          emoji: '🍡',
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
    final controller = Get.find<CategoryController>();
    return Obx(() {
      if (controller.isLoading.value) {
        return const Center(child: KawaiiLoader(label: 'Memuat kategori...'));
      }
      if (controller.categories.isEmpty) {
        return const KawaiiEmpty(
          title: 'Belum ada kategori',
          message: 'Buka tab "Form" untuk menambahkan kategori pertama kamu.',
        );
      }
      return ListView.builder(
        padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
        itemCount: controller.categories.length,
        itemBuilder: (ctx, i) {
          final c = controller.categories[i];
          final accent = AppColors.pastelFor(i);
          return Padding(
            padding: const EdgeInsets.only(bottom: 10),
            child: FadeSlideIn(
              delay: Duration(milliseconds: 50 * (i < 8 ? i : 8)),
              child: KawaiiCard(
                padding: const EdgeInsets.fromLTRB(14, 12, 12, 12),
                child: Row(
                  children: [
                    Container(
                      width: 42,
                      height: 42,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: accent.withValues(alpha: 0.20),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                      ),
                      child: Text(
                        c.name.isEmpty ? '?' : c.name.substring(0, 1).toUpperCase(),
                        style: TextStyle(
                          fontFamily: AppTheme.fontDisplay,
                          fontSize: 19,
                          fontWeight: FontWeight.w800,
                          color: Color.alphaBlend(
                            accent.withValues(alpha: 0.9),
                            AppColors.text,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Text(
                        c.name,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          fontFamily: AppTheme.fontDisplay,
                          fontSize: 16.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.text,
                        ),
                      ),
                    ),
                    // Aksi dibuat sebagai dua tombol bulat, bukan
                    // PopupMenuButton "titik tiga" -> lebih ramah sentuh
                    // dan lebih sesuai nuansa app.
                    KawaiiIconButton(
                      icon: Icons.edit_rounded,
                      tooltip: 'Edit',
                      size: 38,
                      background: AppColors.primaryTint,
                      onTap: () {
                        controller.setFormForEdit(c);
                        DefaultTabController.of(ctx).animateTo(1);
                      },
                    ),
                    const SizedBox(width: 8),
                    KawaiiIconButton(
                      icon: Icons.delete_outline_rounded,
                      tooltip: 'Hapus',
                      size: 38,
                      background: const Color(0xFFFFECEE),
                      iconColor: AppColors.danger,
                      onTap: () => controller.confirmDeleteCategory(c),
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
    final controller = Get.find<CategoryController>();
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 4, 20, 32),
      child: Obx(() {
        final CategoryModel? editing = controller.selectedCategory.value;
        final isEdit = editing != null;
        return Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Center(
              child: KawaiiMascot(
                size: 92,
                mood: isEdit ? MascotMood.wink : MascotMood.joy,
              ),
            ),
            const SizedBox(height: 10),
            Text(
              isEdit ? 'Ubah kategori' : 'Tambah kategori baru',
              textAlign: TextAlign.center,
              style: const TextStyle(
                fontFamily: AppTheme.fontDisplay,
                fontSize: 20,
                fontWeight: FontWeight.w800,
                color: AppColors.text,
              ),
            ),
            const SizedBox(height: 20),
            KawaiiField(
              controller: controller.nameCtrl,
              label: 'Nama Kategori',
              emoji: '🏷️',
              hint: 'Contoh: Boneka, Alat Tulis, Snack',
            ),
            const SizedBox(height: 22),
            KawaiiButton(
              label: isEdit ? 'Simpan Perubahan' : 'Tambah Kategori',
              emoji: isEdit ? '💾' : '➕',
              onPressed: () {
                if (editing != null) {
                  controller.updateCategory(
                    editing.id!,
                    controller.nameCtrl.text,
                  );
                } else {
                  controller.addCategory(controller.nameCtrl.text);
                }
              },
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
        );
      }),
    );
  }
}
