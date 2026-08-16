import 'dart:math';
import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/app/data/providers/db_helper.dart';
import 'package:myshop/app/data/models/product_model.dart';
import 'package:myshop/app/data/models/category_model.dart';
import 'package:myshop/app/modules/auth/controllers/auth_controller.dart';
import 'package:myshop/core/utils/image_util.dart';
import 'package:myshop/core/utils/app_notify.dart';
import 'package:myshop/core/widgets/kawaii_dialog.dart';
import 'package:myshop/core/widgets/kawaii_mascot.dart';

class ProductController extends GetxController {
  final dbHelper = DbHelper();
  final authController = Get.find<AuthController>();

  var allProducts = <ProductModel>[].obs;
  var filteredProducts = <ProductModel>[].obs;
  var categories = <CategoryModel>[].obs;
  var isLoading = false.obs;

  final searchCtrl = TextEditingController();

  // Form fields (tambah/edit produk - khusus admin)
  final nameCtrl = TextEditingController();
  final priceCtrl = TextEditingController();
  final stockCtrl = TextEditingController();
  final descriptionCtrl = TextEditingController();
  var selectedCategory = Rxn<CategoryModel>();
  var selectedProduct = Rxn<ProductModel>();
  var formImagePath = Rxn<String>();
  var isPickingImage = false.obs;

  /// Kategori yang sedang dipakai sebagai filter (null = "Semua").
  /// Ditambahkan untuk redesign: chip kategori di Beranda perlu tahu
  /// mana yang sedang aktif supaya bisa ditandai gradient pink. Sebelum
  /// ini state-nya cuma "hasil filter", tanpa jejak pilihan user.
  var activeCategoryId = Rxn<int>();

  @override
  void onInit() {
    super.onInit();
    fetchProducts();
    fetchCategories();
  }

  Future<void> fetchProducts() async {
    isLoading.value = true;
    try {
      final result = await dbHelper.getProducts();
      // PENTING: allProducts & filteredProducts harus jadi objek List
      // yang TERPISAH (pakai List.of untuk menyalin), bukan sama-sama
      // menunjuk ke `result`. Kalau keduanya menunjuk ke list yang sama,
      // assignAll() di filterByCategory/searchProducts (yang meng-clear
      // isi list lama sebelum diisi ulang) ikut mengosongkan allProducts
      // juga -- akibatnya filter "Semua" jadi membaca dari allProducts
      // yang sudah kepalang kosong, dan produk hilang permanen sampai
      // fetchProducts() dipanggil ulang.
      allProducts.value = List.of(result);
      filteredProducts.value = List.of(result);
    } catch (e) {
      AppNotify.error('Error', 'Gagal memuat produk: $e');
    } finally {
      isLoading.value = false;
    }
  }

  Future<void> fetchCategories() async {
    try {
      categories.value = await dbHelper.getCategories();
    } catch (e) {
      AppNotify.error('Error', 'Gagal memuat kategori: $e');
    }
  }

  void searchProducts(String keyword) {
    if (keyword.trim().isEmpty) {
      filteredProducts.assignAll(List.of(allProducts));
    } else {
      filteredProducts.assignAll(
        allProducts.where((p) => p.name.toLowerCase().contains(keyword.toLowerCase())).toList(),
      );
    }
  }

  void filterByCategory(int? categoryId) {
    activeCategoryId.value = categoryId;
    if (categoryId == null) {
      filteredProducts.assignAll(List.of(allProducts));
    } else {
      filteredProducts.assignAll(
        allProducts.where((p) => p.categoryId == categoryId).toList(),
      );
    }
  }

  /// Pilih gambar dari galeri (validasi format JPG/JPEG/WEBP/PNG & maks 2MB),
  /// lalu simpan ke storage lokal permanen.
  Future<void> pickImage() async {
    isPickingImage.value = true;
    try {
      final path = await ImageUtil.pickAndSaveProductImage();
      if (path != null) {
        // Hapus file gambar lama di form (jika ada & berbeda dari gambar
        // asli produk) supaya tidak menumpuk file yatim saat ganti-ganti.
        if (formImagePath.value != null && formImagePath.value != selectedProduct.value?.image) {
          await ImageUtil.deleteImageFile(formImagePath.value);
        }
        formImagePath.value = path;
      }
    } catch (e) {
      AppNotify.error('Gagal', e.toString().replaceFirst('Exception: ', ''));
    } finally {
      isPickingImage.value = false;
    }
  }

  Future<void> addProduct() async {
    if (nameCtrl.text.trim().isEmpty || priceCtrl.text.trim().isEmpty) {
      AppNotify.error('Belum lengkap', 'Nama & harga wajib diisi ya');
      return;
    }
    if (selectedCategory.value == null) {
      AppNotify.error('Belum lengkap', 'Pilih kategori dulu ya');
      return;
    }

    try {
      // Mock rating: digenerate sekali saat produk dibuat, lalu disimpan
      // sebagai kolom supaya nilainya konsisten tiap kali dibuka.
      final rating = double.parse((3.5 + Random().nextDouble() * 1.5).toStringAsFixed(1));
      final product = ProductModel(
        categoryId: selectedCategory.value!.id!,
        name: nameCtrl.text.trim(),
        price: double.parse(priceCtrl.text),
        stock: int.parse(stockCtrl.text.isEmpty ? '0' : stockCtrl.text),
        description: descriptionCtrl.text.trim(),
        image: formImagePath.value,
        rating: rating,
      );
      await dbHelper.insertProduct(product);
      AppNotify.success('Yeay!', 'Produk baru sudah masuk katalog');
      await fetchProducts();
      clearForm();
    } catch (e) {
      AppNotify.error('Error', 'Gagal tambah produk: $e');
    }
  }

  Future<void> updateProduct() async {
    if (selectedProduct.value == null || selectedCategory.value == null) return;
    try {
      final product = ProductModel(
        id: selectedProduct.value!.id,
        categoryId: selectedCategory.value!.id!,
        name: nameCtrl.text.trim(),
        price: double.parse(priceCtrl.text),
        stock: int.parse(stockCtrl.text.isEmpty ? '0' : stockCtrl.text),
        description: descriptionCtrl.text.trim(),
        image: formImagePath.value,
        rating: selectedProduct.value!.rating, // rating mock tetap dipertahankan
      );
      await dbHelper.updateProduct(product);
      AppNotify.success('Tersimpan!', 'Produk berhasil diperbarui');
      await fetchProducts();
      clearForm();
    } catch (e) {
      AppNotify.error('Error', 'Gagal update produk: $e');
    }
  }

  Future<void> deleteProduct(int id, {String? imagePath}) async {
    try {
      await dbHelper.deleteProduct(id);
      await ImageUtil.deleteImageFile(imagePath);
      AppNotify.success('Beres!', 'Produk berhasil dihapus');
      await fetchProducts();
    } catch (e) {
      AppNotify.error('Error', 'Gagal hapus produk: $e');
    }
  }

  void clearForm() {
    nameCtrl.clear();
    priceCtrl.clear();
    stockCtrl.clear();
    descriptionCtrl.clear();
    selectedCategory.value = null;
    selectedProduct.value = null;
    formImagePath.value = null;
  }

  void setFormForEdit(ProductModel product) {
    selectedProduct.value = product;
    selectedCategory.value = categories.firstWhereOrNull((c) => c.id == product.categoryId);
    nameCtrl.text = product.name;
    priceCtrl.text = product.price.toStringAsFixed(0);
    stockCtrl.text = product.stock.toString();
    descriptionCtrl.text = product.description;
    formImagePath.value = product.image;
  }

  /// Guard manual disinkron (lihat penjelasan di AuthController/
  /// SettingsController) supaya tap ganda tidak numpuk dialog.
  // Guard yang tetap TRUE selama seluruh proses konfirmasi berjalan
  // (termasuk proses async hapus produk di baliknya), dengan reset
  // eksplisit per tombol & dialog dikunci dari back Android/tap di
  // luar. Lihat penjelasan lebih lengkap di SettingsController.
  bool _isDialogBusy = false;

  void confirmDeleteProduct(ProductModel product) {
    if (_isDialogBusy) return;
    _isDialogBusy = true;
    Get.dialog(
      PopScope(
        canPop: false,
        child: KawaiiDialog(
          mood: MascotMood.sad,
          danger: true,
          title: 'Hapus produk ini?',
          message:
              '"${product.name}" akan hilang dari katalog Cutie Shop. '
              'Aksi ini tidak bisa dibatalkan, ya.',
          cancelLabel: 'Batal',
          onCancel: () {
            _isDialogBusy = false;
            Get.back();
          },
          confirmLabel: 'Hapus',
          confirmEmoji: '🗑️',
          onConfirm: () async {
            Get.back();
            await deleteProduct(product.id!, imagePath: product.image);
            _isDialogBusy = false;
          },
        ),
      ),
      barrierDismissible: false,
    );
  }

  @override
  void onClose() {
    searchCtrl.dispose();
    nameCtrl.dispose();
    priceCtrl.dispose();
    stockCtrl.dispose();
    descriptionCtrl.dispose();
    super.onClose();
  }
}
