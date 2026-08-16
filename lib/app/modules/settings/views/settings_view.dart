import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/modules/settings/controllers/settings_controller.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_feedback.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_scaffold.dart';
import 'package:myshop/core/widgets/kawaii_surface.dart';

class SettingsView extends GetView<SettingsController> {
  const SettingsView({super.key});

  @override
  Widget build(BuildContext context) {
    return KawaiiScaffold(
      title: 'Pengaturan',
      emoji: '⚙️',
      body: Obx(() {
        final user = controller.authController.currentUser.value;
        if (user == null) {
          return KawaiiEmpty(
            title: 'Kamu belum masuk',
            message: 'Login dulu supaya bisa mengatur akun Cutie Shop kamu.',
            mood: MascotMood.sleepy,
            action: KawaiiButton(
              label: 'Ke halaman Login',
              emoji: '🎀',
              expanded: false,
              onPressed: () => Get.toNamed(Routes.login),
            ),
          );
        }
        final isAdmin = user.isAdmin;

        return ListView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 32),
          children: [
            // --- Kartu profil ---
            PopIn(
              child: Container(
                padding: const EdgeInsets.fromLTRB(18, 18, 18, 18),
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
                    Container(
                      padding: const EdgeInsets.all(6),
                      decoration: const BoxDecoration(
                        color: Colors.white,
                        shape: BoxShape.circle,
                        boxShadow: AppShadows.tiny,
                      ),
                      child: KawaiiMascot(
                        size: 62,
                        mood: isAdmin ? MascotMood.wow : MascotMood.happy,
                        floating: false,
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            user.username,
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: const TextStyle(
                              fontFamily: AppTheme.fontDisplay,
                              fontSize: 21,
                              fontWeight: FontWeight.w800,
                              color: AppColors.text,
                            ),
                          ),
                          const SizedBox(height: 6),
                          KawaiiBadge(
                            label: isAdmin ? 'Admin' : 'Pelanggan',
                            emoji: isAdmin ? '👑' : '🛍️',
                            color: isAdmin
                                ? AppColors.lavender
                                : AppColors.primary,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ),
            const SizedBox(height: 22),

            // --- Toggle mode admin ---
            const KawaiiSectionTitle(title: 'Mode Akun', emoji: '👑'),
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 80),
              child: KawaiiCard(
                padding: const EdgeInsets.fromLTRB(16, 12, 12, 12),
                child: Row(
                  children: [
                    const Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Text(
                            'Aktifkan mode Admin',
                            style: TextStyle(
                              fontFamily: AppTheme.fontDisplay,
                              fontSize: 16,
                              fontWeight: FontWeight.w600,
                              color: AppColors.text,
                            ),
                          ),
                          SizedBox(height: 2),
                          Text(
                            'Buka akses Kelola Kategori & Produk',
                            style: TextStyle(
                              fontFamily: AppTheme.fontBody,
                              fontSize: 12.5,
                              fontWeight: FontWeight.w500,
                              color: AppColors.textSoft,
                            ),
                          ),
                        ],
                      ),
                    ),
                    Switch(
                      value: isAdmin,
                      onChanged: (value) {
                        if (value) {
                          controller.confirmBecomeAdmin();
                        } else {
                          controller.confirmExitAdmin();
                        }
                      },
                    ),
                  ],
                ),
              ),
            ),

            // --- Menu admin ---
            if (isAdmin) ...[
              const SizedBox(height: 22),
              const KawaiiSectionTitle(title: 'Menu Admin', emoji: '🧺'),
              const SizedBox(height: 12),
              FadeSlideIn(
                delay: const Duration(milliseconds: 120),
                child: _MenuTile(
                  emoji: '🍡',
                  title: 'Kelola Kategori',
                  subtitle: 'Tambah, ubah, atau hapus kategori',
                  accent: AppColors.lavender,
                  onTap: () => Get.toNamed(Routes.category),
                ),
              ),
              const SizedBox(height: 10),
              FadeSlideIn(
                delay: const Duration(milliseconds: 180),
                child: _MenuTile(
                  emoji: '🧸',
                  title: 'Kelola Produk',
                  subtitle: 'Atur katalog, harga, stok, dan gambar',
                  accent: AppColors.mint,
                  onTap: () => Get.toNamed(Routes.product),
                ),
              ),
            ],

            const SizedBox(height: 28),
            FadeSlideIn(
              delay: const Duration(milliseconds: 240),
              child: KawaiiGhostButton(
                label: 'Logout',
                emoji: '👋',
                color: AppColors.danger,
                onPressed: controller.confirmLogout,
              ),
            ),
            const SizedBox(height: 18),
            const Center(
              child: Text(
                'Cutie Shop v1.1 · dibuat dengan 💖',
                style: TextStyle(
                  fontFamily: AppTheme.fontBody,
                  fontSize: 11.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textFaint,
                ),
              ),
            ),
          ],
        );
      }),
    );
  }
}

/// Baris menu dengan ikon emoji berlatar pastel — pengganti [ListTile]
/// polos supaya tiap menu punya identitas warna sendiri.
class _MenuTile extends StatelessWidget {
  const _MenuTile({
    required this.emoji,
    required this.title,
    required this.subtitle,
    required this.accent,
    required this.onTap,
  });

  final String emoji;
  final String title;
  final String subtitle;
  final Color accent;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Bouncy(
      onTap: onTap,
      scale: 0.97,
      child: KawaiiCard(
        padding: const EdgeInsets.fromLTRB(14, 14, 16, 14),
        child: Row(
          children: [
            Container(
              width: 44,
              height: 44,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.18),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Text(emoji, style: const TextStyle(fontSize: 20)),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontDisplay,
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontBody,
                      fontSize: 12.5,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSoft,
                    ),
                  ),
                ],
              ),
            ),
            const Icon(
              Icons.chevron_right_rounded,
              color: AppColors.textFaint,
            ),
          ],
        ),
      ),
    );
  }
}
