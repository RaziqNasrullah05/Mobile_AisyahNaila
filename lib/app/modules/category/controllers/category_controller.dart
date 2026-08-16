import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/data/providers/db_helper.dart';
import 'package:myshop/app/data/models/category_model.dart';
import 'package:myshop/app/modules/auth/controllers/auth_controller.dart';
import 'package:myshop/app/modules/product/controllers/product_controller.dart';
import 'package:myshop/app/routes/app_routes.dart';
import 'package:myshop/core/utils/app_notify.dart';
import 'package:myshop/core/widgets/kawaii_dialog.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';

class CategoryController extends GetxController {
  final dbHelper = DbHelper();
  final authController = Get.find<AuthController>();

  var categories = <CategoryModel>[].obs;
  var isLoading = false.obs;

  final nameCtrl = TextEditingController();
  var selectedCategory = Rxn<CategoryModel>();

  @override
  void onInit() {
    super.onInit();
    fetchCategories();
  }

  Future<void> fetchCategories() async {
    isLoading.value = true;
    try {
      categories.value = await dbHelper.getCategories();
    } catch (e) {
      AppNotify.error('Error', 'Gagal memuat kategori: $e');
    } finally {
      isLoading.value = false;
    }
  }

  /// ProductController bersifat permanent dan punya daftar kategori
  /// SENDIRI (dipakai untuk dropdown Form Produk & lookup nama kategori
  /// di daftar/detail produk). Daftar itu cuma di-fetch sekali saat app
  /// pertama kali dibuka, jadi harus disinkronkan manual tiap kali ada
  /// perubahan data kategori di sini -- kalau tidak, kategori baru baru
  /// muncul di form produk setelah hot restart.
  Future<void> _syncProductControllerCategories() async {
    if (Get.isRegistered<ProductController>()) {
      await Get.find<ProductController>().fetchCategories();
    }
  }

  Future<void> addCategory(String name) async {
    if (name.trim().isEmpty) {
      AppNotify.error('Eh, kosong~', 'Nama kategori belum diisi');
      return;
    }
    await dbHelper.insertCategory(CategoryModel(name: name.trim()));
    AppNotify.success('Tersimpan!', 'Kategori baru siap dipakai');
    await fetchCategories();
    await _syncProductControllerCategories();
    clearForm();
  }

  Future<void> updateCategory(int id, String name) async {
    if (name.trim().isEmpty) {
      AppNotify.error('Eh, kosong~', 'Nama kategori belum diisi');
      return;
    }
    await dbHelper.updateCategory(CategoryModel(id: id, name: name.trim()));
    AppNotify.success('Diperbarui!', 'Nama kategori sudah diganti');
    await fetchCategories();
    await _syncProductControllerCategories();
    clearForm();
  }

  // Guard yang tetap TRUE selama seluruh proses konfirmasi berjalan,
  // termasuk proses async (DB write) di balik tombol aksinya -- bukan
  // cuma selama dialog tampil di layar. Direset EKSPLISIT di titik yang
  // tepat untuk tiap tombol, dan dialog dikunci dari back Android/tap
  // di luar (PopScope canPop:false + barrierDismissible:false) supaya
  // satu-satunya jalan keluar memang lewat tombolnya. Lihat penjelasan
  // lebih lengkap di SettingsController.
  bool _isDialogBusy = false;

  /// Alur hapus kategori:
  /// - Jika masih ada produk terkait -> dialog konfirmasi berisi jumlah
  ///   produk + tombol "Lihat Produk" yang navigasi ke halaman Kelola
  ///   Produk (sudah difilter kategori ini) untuk pembersihan manual.
  /// - Jika sudah kosong -> dialog konfirmasi hapus biasa (Ya/Tidak).
  Future<void> confirmDeleteCategory(CategoryModel category) async {
    if (_isDialogBusy) return;
    _isDialogBusy = true;
    final productCount = await dbHelper.countProductsByCategory(category.id!);

    if (productCount > 0) {
      Get.dialog(
        PopScope(
          canPop: false,
          child: KawaiiDialog(
            mood: MascotMood.wow,
            title: 'Masih ada isinya!',
            message:
                'Kategori "${category.name}" masih menaungi $productCount produk. '
                'Pindahkan atau hapus produknya dulu ya.',
            cancelLabel: 'Batal',
            onCancel: () {
              _isDialogBusy = false;
              Get.back();
            },
            confirmLabel: 'Lihat Produk',
            confirmEmoji: '🔎',
            onConfirm: () {
              _isDialogBusy = false;
              Get.back();
              Get.toNamed(Routes.product, arguments: category.id);
            },
          ),
        ),
        barrierDismissible: false,
      );
      return;
    }

    Get.dialog(
      PopScope(
        canPop: false,
        child: KawaiiDialog(
          mood: MascotMood.sad,
          danger: true,
          title: 'Hapus kategori ini?',
          message: 'Kategori "${category.name}" akan dihapus permanen.',
          cancelLabel: 'Batal',
          onCancel: () {
            _isDialogBusy = false;
            Get.back();
          },
          confirmLabel: 'Ya, hapus',
          confirmEmoji: '🗑️',
          onConfirm: () async {
            Get.back();
            await dbHelper.deleteCategory(category.id!);
            AppNotify.success('Beres!', 'Kategori berhasil dihapus');
            await fetchCategories();
            await _syncProductControllerCategories();
            _isDialogBusy = false;
          },
        ),
      ),
      barrierDismissible: false,
    );
  }

  void clearForm() {
    nameCtrl.clear();
    selectedCategory.value = null;
  }

  void setFormForEdit(CategoryModel category) {
    selectedCategory.value = category;
    nameCtrl.text = category.name;
  }

  @override
  void onClose() {
    nameCtrl.dispose();
    super.onClose();
  }
}
