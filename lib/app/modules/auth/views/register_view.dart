import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/modules/auth/controllers/auth_controller.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/utils/app_notify.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_field.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';
import 'package:myshop/core/widgets/kawaii_scaffold.dart';

class RegisterView extends StatefulWidget {
  const RegisterView({super.key});

  @override
  State<RegisterView> createState() => _RegisterViewState();
}

class _RegisterViewState extends State<RegisterView> {
  final authController = Get.find<AuthController>();
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  final confirmCtrl = TextEditingController();
  bool isLoading = false;

  Future<void> _submit() async {
    setState(() => isLoading = true);
    final error = await authController.register(
      usernameCtrl.text,
      passwordCtrl.text,
      confirmCtrl.text,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (error != null) {
      AppNotify.error('Belum berhasil', error);
    } else {
      AppNotify.success('Yeay, akun jadi!', 'Silakan login pakai akun barumu');
      Get.offNamed(Routes.login);
    }
  }

  @override
  void dispose() {
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KawaiiScaffold(
      title: 'Daftar',
      emoji: '🌸',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            const PopIn(
              child: Center(
                child: KawaiiMascot(size: 108, mood: MascotMood.love),
              ),
            ),
            const SizedBox(height: 14),
            const FadeSlideIn(
              delay: Duration(milliseconds: 100),
              child: Text(
                'Gabung jadi Cutie!',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.fontDisplay,
                  fontSize: 25,
                  fontWeight: FontWeight.w800,
                  color: AppColors.text,
                ),
              ),
            ),
            const SizedBox(height: 4),
            const FadeSlideIn(
              delay: Duration(milliseconds: 160),
              child: Text(
                'Cukup tiga isian, langsung bisa belanja~',
                textAlign: TextAlign.center,
                style: TextStyle(
                  fontFamily: AppTheme.fontBody,
                  fontSize: 13.5,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSoft,
                ),
              ),
            ),
            const SizedBox(height: 28),

            FadeSlideIn(
              delay: const Duration(milliseconds: 220),
              child: KawaiiField(
                controller: usernameCtrl,
                label: 'Username',
                emoji: '👤',
                hint: 'Mau dipanggil apa?',
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 280),
              child: KawaiiField(
                controller: passwordCtrl,
                label: 'Password',
                emoji: '🔒',
                hint: 'Minimal yang gampang kamu ingat',
                obscureText: true,
                textInputAction: TextInputAction.next,
              ),
            ),
            const SizedBox(height: 16),
            FadeSlideIn(
              delay: const Duration(milliseconds: 330),
              child: KawaiiField(
                controller: confirmCtrl,
                label: 'Konfirmasi Password',
                emoji: '🔁',
                hint: 'Ketik ulang password tadi',
                obscureText: true,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => isLoading ? null : _submit(),
              ),
            ),
            const SizedBox(height: 26),

            FadeSlideIn(
              delay: const Duration(milliseconds: 390),
              child: KawaiiButton(
                label: 'Daftar Sekarang',
                emoji: '🧁',
                loading: isLoading,
                onPressed: isLoading ? null : _submit,
              ),
            ),
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 440),
              child: KawaiiGhostButton(
                label: 'Sudah punya akun? Masuk',
                emoji: '🎀',
                onPressed: () => Get.back(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
