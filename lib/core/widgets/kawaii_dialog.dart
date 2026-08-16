import 'package:flutter/material.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';

/// Dialog konfirmasi bergaya Cutie Shop — pengganti [AlertDialog].
///
/// Dipakai sebagai DROP-IN: seluruh pemanggil tetap memakai pola lama
/// `Get.dialog(PopScope(canPop: false, child: ...), barrierDismissible: false)`
/// beserta guard anti-tap-ganda di masing-masing controller. Yang berubah
/// hanya lapisan tampilannya, sehingga penanganan race condition dialog
/// yang sudah diperbaiki sebelumnya tidak ikut tersentuh.
class KawaiiDialog extends StatelessWidget {
  const KawaiiDialog({
    super.key,
    required this.title,
    required this.message,
    required this.confirmLabel,
    required this.onConfirm,
    this.cancelLabel,
    this.onCancel,
    this.mood = MascotMood.happy,
    this.danger = false,
    this.confirmEmoji,
  });

  final String title;
  final String message;
  final String confirmLabel;
  final VoidCallback onConfirm;
  final String? cancelLabel;
  final VoidCallback? onCancel;
  final MascotMood mood;

  /// Mewarnai tombol utama dengan gradient "bahaya" (hapus/logout).
  final bool danger;
  final String? confirmEmoji;

  @override
  Widget build(BuildContext context) {
    final confirmButton = danger
        ? KawaiiButton.danger(
            label: confirmLabel,
            emoji: confirmEmoji,
            onPressed: onConfirm,
            height: 48,
          )
        : KawaiiButton(
            label: confirmLabel,
            emoji: confirmEmoji,
            onPressed: onConfirm,
            height: 48,
          );

    return Dialog(
      backgroundColor: Colors.transparent,
      elevation: 0,
      insetPadding: const EdgeInsets.symmetric(horizontal: 28, vertical: 24),
      child: PopIn(
        from: 0.85,
        child: Stack(
          clipBehavior: Clip.none,
          alignment: Alignment.topCenter,
          children: [
            Container(
              margin: const EdgeInsets.only(top: 42),
              padding: const EdgeInsets.fromLTRB(22, 54, 22, 20),
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(AppRadius.xl),
                border: Border.all(color: AppColors.border, width: 1.6),
                boxShadow: AppShadows.lifted,
              ),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    title,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontDisplay,
                      fontSize: 21,
                      fontWeight: FontWeight.w800,
                      color: AppColors.text,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    message,
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      fontFamily: AppTheme.fontBody,
                      fontSize: 14,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textSoft,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),
                  if (cancelLabel != null)
                    Row(
                      children: [
                        Expanded(
                          child: KawaiiGhostButton(
                            label: cancelLabel!,
                            onPressed: onCancel,
                            height: 48,
                            color: AppColors.textSoft,
                          ),
                        ),
                        const SizedBox(width: 10),
                        Expanded(child: confirmButton),
                      ],
                    )
                  else
                    confirmButton,
                ],
              ),
            ),
            // Maskot mengintip di atas kartu — sentuhan kecil yang bikin
            // dialog konfirmasi tidak terasa seperti peringatan sistem.
            Positioned(
              top: 0,
              left: 0,
              right: 0,
              child: Center(
                child: Container(
                  padding: const EdgeInsets.all(6),
                  decoration: const BoxDecoration(
                    color: Colors.white,
                    shape: BoxShape.circle,
                    boxShadow: AppShadows.soft,
                  ),
                  child: KawaiiMascot(size: 72, mood: mood, floating: false),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
