import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/modules/auth/controllers/auth_controller.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/utils/app_notify.dart';
import 'package:myshop/core/widgets/kawaii_dialog.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';

class SettingsController extends GetxController {
  final authController = Get.find<AuthController>();

  // Guard yang tetap TRUE selama seluruh proses konfirmasi berjalan --
  // termasuk proses async (DB write) di balik tombol "Ya", bukan cuma
  // selama dialog tampil di layar.
  //
  // Sebelumnya guard direset begitu dialog DITUTUP (lewat whenComplete
  // pada Get.dialog()), padahal proses setAdminStatus()/logout() di
  // baliknya masih jalan beberapa saat lagi setelah Get.back(). Kalau
  // user tap ulang di jendela waktu itu (switch belum keliatan berubah,
  // jadi wajar dikira tap pertama belum kena), guard sudah kepalang
  // direset -> dialog kedua numpuk di atas proses yang masih berjalan.
  //
  // Sekarang direset EKSPLISIT di titik yang tepat: langsung untuk
  // "Tidak", dan SETELAH proses async selesai untuk "Ya". Dialog juga
  // dikunci dari tombol back Android & tap di luar (PopScope
  // canPop:false + barrierDismissible:false) supaya satu-satunya jalan
  // keluar memang lewat salah satu tombol itu -- guard dijamin selalu
  // direset dengan benar, tidak ada jalur bocor.
  bool _isBusy = false;

  void confirmBecomeAdmin() {
    if (_isBusy) return;
    _isBusy = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: KawaiiDialog(
          mood: MascotMood.wow,
          title: 'Jadi Admin?',
          message:
              'Kamu akan dapat akses Kelola Kategori & Kelola Produk. Lanjutkan?',
          cancelLabel: 'Nanti',
          onCancel: () {
            _isBusy = false;
            Get.back();
          },
          confirmLabel: 'Ya, siap!',
          confirmEmoji: '👑',
          onConfirm: () async {
            Get.back();
            await authController.setAdminStatus(true);
            _isBusy = false;
            AppNotify.success('Yeay!', 'Kamu sekarang Admin Cutie Shop');
          },
        ),
      ),
      barrierDismissible: false,
    );
  }

  void confirmExitAdmin() {
    if (_isBusy) return;
    _isBusy = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: KawaiiDialog(
          mood: MascotMood.sleepy,
          title: 'Keluar dari Admin?',
          message:
              'Akses Kelola Kategori & Kelola Produk akan ditutup dulu. Lanjutkan?',
          cancelLabel: 'Batal',
          onCancel: () {
            _isBusy = false;
            Get.back();
          },
          confirmLabel: 'Ya, keluar',
          confirmEmoji: '👋',
          onConfirm: () async {
            Get.back();
            await authController.setAdminStatus(false);
            _isBusy = false;
            AppNotify.info('Oke~', 'Kamu keluar dari mode Admin');
          },
        ),
      ),
      barrierDismissible: false,
    );
  }

  void confirmLogout() {
    if (_isBusy) return;
    _isBusy = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: KawaiiDialog(
          mood: MascotMood.sad,
          danger: true,
          title: 'Yakin mau pergi?',
          message: 'Mochi bakal kangen. Kamu akan keluar dari akun ini.',
          cancelLabel: 'Tetap di sini',
          onCancel: () {
            _isBusy = false;
            Get.back();
          },
          confirmLabel: 'Logout',
          confirmEmoji: '🚪',
          onConfirm: () async {
            Get.back();
            await authController.logout();
            _isBusy = false;
            Get.offAllNamed(Routes.home);
          },
        ),
      ),
      barrierDismissible: false,
    );
  }
}
