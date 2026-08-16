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

class LoginView extends StatefulWidget {
  const LoginView({super.key});

  @override
  State<LoginView> createState() => _LoginViewState();
}

class _LoginViewState extends State<LoginView> {
  final authController = Get.find<AuthController>();
  final usernameCtrl = TextEditingController();
  final passwordCtrl = TextEditingController();
  bool rememberMe = false;
  bool isLoading = false;
  bool obscurePassword = true;

  Future<void> _submit() async {
    setState(() => isLoading = true);
    final error = await authController.login(
      usernameCtrl.text,
      passwordCtrl.text,
      rememberMe,
    );
    if (!mounted) return;
    setState(() => isLoading = false);
    if (error != null) {
      AppNotify.error('Belum berhasil', error);
    } else {
      Get.offAllNamed(Routes.home);
    }
  }

  @override
  void dispose() {
    usernameCtrl.dispose();
    passwordCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return KawaiiScaffold(
      title: 'Masuk',
      emoji: '🎀',
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(24, 4, 24, 40),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            // --- Hero maskot ---
            const PopIn(
              child: Center(
                child: KawaiiMascot(size: 116, mood: MascotMood.wink),
              ),
            ),
            const SizedBox(height: 14),
            const FadeSlideIn(
              delay: Duration(milliseconds: 100),
              child: Text(
                'Selamat datang kembali!',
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
                'Mochi sudah nungguin kamu dari tadi~',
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
                hint: 'Nama panggilan kamu',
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
                hint: 'Rahasia kamu',
                obscureText: obscurePassword,
                textInputAction: TextInputAction.done,
                onSubmitted: (_) => isLoading ? null : _submit(),
                suffix: Bouncy(
                  scale: 0.85,
                  onTap: () =>
                      setState(() => obscurePassword = !obscurePassword),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      obscurePassword
                          ? Icons.visibility_rounded
                          : Icons.visibility_off_rounded,
                      size: 20,
                      color: AppColors.textFaint,
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 14),

            // --- Ingat saya (kotak centang kustom berbentuk membulat) ---
            FadeSlideIn(
              delay: const Duration(milliseconds: 320),
              child: Align(
                alignment: Alignment.centerLeft,
                child: Bouncy(
                  scale: 0.96,
                  onTap: () => setState(() => rememberMe = !rememberMe),
                  child: Padding(
                    padding: const EdgeInsets.symmetric(vertical: 4),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        AnimatedContainer(
                          duration: const Duration(milliseconds: 200),
                          width: 24,
                          height: 24,
                          decoration: BoxDecoration(
                            color: rememberMe
                                ? AppColors.primary
                                : Colors.white,
                            borderRadius: BorderRadius.circular(9),
                            border: Border.all(
                              color: rememberMe
                                  ? AppColors.primary
                                  : AppColors.border,
                              width: 1.8,
                            ),
                          ),
                          child: rememberMe
                              ? const Icon(
                                  Icons.check_rounded,
                                  size: 16,
                                  color: Colors.white,
                                )
                              : null,
                        ),
                        const SizedBox(width: 10),
                        const Text(
                          'Ingat saya',
                          style: TextStyle(
                            fontFamily: AppTheme.fontBody,
                            fontSize: 13.5,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textSoft,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),
            ),
            const SizedBox(height: 24),

            FadeSlideIn(
              delay: const Duration(milliseconds: 380),
              child: KawaiiButton(
                label: 'Masuk',
                emoji: '💖',
                loading: isLoading,
                onPressed: isLoading ? null : _submit,
              ),
            ),
            const SizedBox(height: 12),
            FadeSlideIn(
              delay: const Duration(milliseconds: 430),
              child: KawaiiGhostButton(
                label: 'Belum punya akun? Daftar',
                emoji: '🌸',
                onPressed: () => Get.toNamed(Routes.register),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
