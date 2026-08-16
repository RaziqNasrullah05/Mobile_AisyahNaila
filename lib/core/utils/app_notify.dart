import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';

/// Pengganti Get.snackbar().
///
/// === Kenapa tetap ScaffoldMessenger (JANGAN diganti Get.snackbar) ===
/// Get.snackbar() dari GetX punya bug lama yang sampai sekarang belum
/// diperbaiki di library-nya sendiri: kalau Get.dialog()/Get.back()
/// dipanggil SELAGI snackbar masih dalam proses animasi keluar,
/// AnimationController internal snackbar itu bisa diakses setelah
/// disposed -> crash (lihat laporan resmi di GitHub jonataslaw/getx,
/// issue #2196, #2257, #3055, #748 -- semuanya soal race condition yang
/// sama, masih terbuka/belum ada fix permanen). Get.closeAllSnackbars()
/// juga cuma membatalkan ANTREAN snackbar berikutnya, bukan langsung
/// menghilangkan snackbar yang SEDANG tampil di layar.
///
/// ScaffoldMessenger bawaan Flutter sepenuhnya terpisah dari sistem
/// overlay/dialog GetX, jadi tidak kena masalah ini sama sekali. Dipakai
/// di sini sebagai pengganti total, bukan sekadar tambahan guard.
///
/// === Bagian yang di-redesign (tema Cutie Shop) ===
/// Kartu snackbar-nya digambar sendiri: SnackBar aslinya dibuat
/// transparan tanpa bayangan & padding, lalu isinya diganti kartu putih
/// membulat dengan maskot berekspresi sesuai jenis pesan. Jadi tampilan
/// berubah total TANPA menyentuh mekanisme anti-crash di atas.
class AppNotify {
  AppNotify._();

  /// Berhasil — maskot senang, aksen hijau mint.
  static void success(String title, String message) => _show(
    title,
    message,
    accent: AppColors.success,
    mood: MascotMood.love,
    emoji: '🎉',
  );

  /// Gagal — maskot murung, aksen pink kemerahan (tetap pastel, tidak
  /// merah menyala, supaya nada app tetap ramah).
  static void error(String title, String message) => _show(
    title,
    message,
    accent: AppColors.danger,
    mood: MascotMood.sad,
    emoji: '🥺',
  );

  /// Informasi netral — maskot mengedip, aksen lavender.
  static void info(String title, String message) => _show(
    title,
    message,
    accent: AppColors.info,
    mood: MascotMood.wink,
    emoji: '💌',
  );

  static void _show(
    String title,
    String message, {
    required Color accent,
    required MascotMood mood,
    required String emoji,
  }) {
    final context = Get.context;
    if (context == null) return;
    final messenger = ScaffoldMessenger.of(context);
    // Langsung hilangkan notifikasi sebelumnya (kalau ada) supaya tidak
    // mengantre lama, lalu tampilkan yang baru.
    messenger.hideCurrentSnackBar();
    messenger.showSnackBar(
      SnackBar(
        backgroundColor: Colors.transparent,
        elevation: 0,
        padding: EdgeInsets.zero,
        behavior: SnackBarBehavior.floating,
        dismissDirection: DismissDirection.horizontal,
        margin: const EdgeInsets.fromLTRB(16, 0, 16, 18),
        duration: const Duration(milliseconds: 2800),
        content: _KawaiiToast(
          title: title,
          message: message,
          accent: accent,
          mood: mood,
          emoji: emoji,
        ),
      ),
    );
  }
}

class _KawaiiToast extends StatelessWidget {
  const _KawaiiToast({
    required this.title,
    required this.message,
    required this.accent,
    required this.mood,
    required this.emoji,
  });

  final String title;
  final String message;
  final Color accent;
  final MascotMood mood;
  final String emoji;

  @override
  Widget build(BuildContext context) {
    return PopIn(
      from: 0.9,
      duration: const Duration(milliseconds: 420),
      child: Container(
        padding: const EdgeInsets.fromLTRB(10, 10, 16, 10),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.lg),
          border: Border.all(color: accent.withValues(alpha: 0.35), width: 1.6),
          boxShadow: [
            BoxShadow(
              color: accent.withValues(alpha: 0.28),
              blurRadius: 22,
              offset: const Offset(0, 10),
            ),
          ],
        ),
        child: Row(
          children: [
            // Maskot dalam lingkaran pastel senada dengan jenis pesan.
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(
                color: accent.withValues(alpha: 0.16),
                shape: BoxShape.circle,
              ),
              alignment: Alignment.center,
              child: KawaiiMascot(
                size: 40,
                mood: mood,
                color: accent.withValues(alpha: 0.42),
                bowColor: accent,
                floating: false,
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          title,
                          overflow: TextOverflow.ellipsis,
                          style: const TextStyle(
                            fontFamily: AppTheme.fontDisplay,
                            fontSize: 16,
                            fontWeight: FontWeight.w800,
                            color: AppColors.text,
                            height: 1.15,
                          ),
                        ),
                      ),
                      const SizedBox(width: 6),
                      Wobble(
                        degrees: 10,
                        duration: const Duration(milliseconds: 900),
                        child: Text(
                          emoji,
                          style: const TextStyle(fontSize: 14),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 2),
                  Text(
                    message,
                    maxLines: 3,
                    overflow: TextOverflow.ellipsis,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontBody,
                      fontSize: 13,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSoft,
                      height: 1.35,
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
