import 'dart:io';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

class ImageUtil {
  static const List<String> allowedExtensions = ['.jpg', '.jpeg', '.webp', '.png'];
  static const int maxSizeBytes = 2 * 1024 * 1024; // 2MB

  /// Membuka image picker (galeri), validasi format & ukuran, lalu
  /// menyalin file ke folder permanen aplikasi (bukan cache/temp) supaya
  /// tidak hilang sewaktu-waktu.
  ///
  /// Return path absolut file tersimpan, atau null bila user membatalkan.
  /// Melempar [Exception] dengan pesan siap-tampil bila validasi gagal.
  static Future<String?> pickAndSaveProductImage() async {
    final picker = ImagePicker();
    final XFile? picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked == null) return null;

    final ext = p.extension(picked.path).toLowerCase();
    if (!allowedExtensions.contains(ext)) {
      throw Exception('Format gambar tidak didukung. Gunakan JPG, JPEG, WEBP, atau PNG.');
    }

    final file = File(picked.path);
    final sizeBytes = await file.length();
    if (sizeBytes > maxSizeBytes) {
      throw Exception('Ukuran gambar maksimal 2MB.');
    }

    final docsDir = await getApplicationDocumentsDirectory();
    final imagesDir = Directory(p.join(docsDir.path, 'product_images'));
    if (!await imagesDir.exists()) {
      await imagesDir.create(recursive: true);
    }

    final fileName = 'product_${DateTime.now().millisecondsSinceEpoch}$ext';
    final savedPath = p.join(imagesDir.path, fileName);
    await file.copy(savedPath);

    return savedPath;
  }

  /// Hapus file gambar lama dari storage lokal (dipanggil saat gambar
  /// diganti atau produk dihapus), supaya tidak menumpuk file yatim.
  static Future<void> deleteImageFile(String? path) async {
    if (path == null || path.isEmpty) return;
    try {
      final file = File(path);
      if (await file.exists()) {
        await file.delete();
      }
    } catch (_) {
      // Abaikan error hapus file, tidak kritikal untuk alur utama.
    }
  }
}
