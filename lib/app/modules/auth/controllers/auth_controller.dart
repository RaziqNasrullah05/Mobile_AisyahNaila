import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:myshop/app/data/providers/db_helper.dart';
import 'package:myshop/app/data/models/user_model.dart';
import 'package:myshop/core/utils/password_util.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/widgets/kawaii_dialog.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';

class AuthController extends GetxController {
  final dbHelper = DbHelper();

  var currentUser = Rxn<UserModel>();
  bool get isLoggedIn => currentUser.value != null;
  bool get isAdmin => currentUser.value?.isAdmin ?? false;

  static const _prefKeyUsername = 'remembered_username';

  /// Dipanggil sekali di main() sebelum runApp, supaya user yang login
  /// dengan "Ingat saya" tercentang otomatis masuk lagi tanpa perlu
  /// login ulang tiap buka app.
  Future<void> loadSession() async {
    final prefs = await SharedPreferences.getInstance();
    final username = prefs.getString(_prefKeyUsername);
    if (username != null) {
      final user = await dbHelper.getUserByUsername(username);
      if (user != null) {
        currentUser.value = user;
      }
    }
  }

  /// Return null bila sukses, atau pesan error bila gagal.
  Future<String?> register(String username, String password, String confirmPassword) async {
    if (username.trim().isEmpty || password.isEmpty) {
      return 'Username & password wajib diisi';
    }
    if (password != confirmPassword) {
      return 'Konfirmasi password tidak cocok';
    }
    final taken = await dbHelper.isUsernameTaken(username.trim());
    if (taken) {
      return 'Username sudah digunakan';
    }
    final user = UserModel(
      username: username.trim(),
      password: PasswordUtil.hash(password),
      isAdmin: false,
    );
    await dbHelper.insertUser(user);
    return null;
  }

  /// Return null bila sukses, atau pesan error bila gagal.
  Future<String?> login(String username, String password, bool rememberMe) async {
    if (username.trim().isEmpty || password.isEmpty) {
      return 'Username & password wajib diisi';
    }
    final user = await dbHelper.getUserByUsername(username.trim());
    if (user == null || !PasswordUtil.verify(password, user.password)) {
      return 'Username atau password salah';
    }
    currentUser.value = user;

    final prefs = await SharedPreferences.getInstance();
    if (rememberMe) {
      await prefs.setString(_prefKeyUsername, user.username);
    } else {
      await prefs.remove(_prefKeyUsername);
    }
    return null;
  }

  /// Logout selalu manual (tidak otomatis logout tiap buka app).
  ///
  /// PENTING: currentUser.value diubah SETELAH await, bukan sebelumnya.
  /// Method ini dipanggil tepat setelah Get.back() menutup dialog
  /// konfirmasi -- kalau currentUser.value (reaktif, dipantau Obx) diubah
  /// sebelum ada jeda await, perubahannya jalan sinkron di call stack
  /// yang sama dengan Get.back() yang sedang memproses build ulang,
  /// menyebabkan "setState() called during build". Await pada
  /// SharedPreferences.getInstance() memberi jeda satu microtask yang
  /// cukup untuk keluar dari fase build tersebut sebelum state diubah.
  Future<void> logout() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.remove(_prefKeyUsername);
    currentUser.value = null;
  }

  /// Toggle status admin. Role nempel di akun (tersimpan di tabel users),
  /// bukan sekadar flag lokal per-device. Konfirmasi dialog ditangani di UI.
  Future<void> setAdminStatus(bool value) async {
    final user = currentUser.value;
    if (user == null || user.id == null) return;
    await dbHelper.updateUserAdminStatus(user.id!, value);
    currentUser.value = user.copyWith(isAdmin: value);
  }

  /// Guard reusable: guest yang menekan aksi selain scroll katalog akan
  /// diminta login lewat dialog ini.
  ///
  /// _isLoginDialogOpen di-set SINKRON (bukan mengandalkan
  /// Get.isDialogOpen yang baru ter-update setelah frame Navigator
  /// selesai push) supaya tap ganda tidak numpuk dua dialog sekaligus.
  bool _isLoginDialogOpen = false;

  bool ensureLoggedIn() {
    if (isLoggedIn) return true;
    if (_isLoginDialogOpen) return false;
    _isLoginDialogOpen = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: KawaiiDialog(
          mood: MascotMood.wink,
          title: 'Login dulu yuk!',
          message:
              'Fitur ini khusus member Cutie Shop. Masuk sebentar, prosesnya cepat kok.',
          cancelLabel: 'Nanti',
          onCancel: () {
            _isLoginDialogOpen = false;
            Get.back();
          },
          confirmLabel: 'Login',
          confirmEmoji: '🎀',
          onConfirm: () {
            _isLoginDialogOpen = false;
            Get.back();
            Get.toNamed(Routes.login);
          },
        ),
      ),
      barrierDismissible: false,
    );
    return false;
  }
}
