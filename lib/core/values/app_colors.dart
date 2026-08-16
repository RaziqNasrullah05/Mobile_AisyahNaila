import 'package:flutter/material.dart';

/// Palet warna Cutie Shop — tema kawaii pink pastel.
///
/// Aturan pakai:
/// - [primary] untuk aksi utama & aksen (tombol, harga, ikon aktif).
/// - [lavender]/[mint]/[lemon]/[peach] hanya sebagai bumbu (badge, blob
///   latar, ikon kategori) supaya layar tidak jadi pink polos semua.
/// - Teks TIDAK pernah pakai hitam murni — pakai [text]/[textSoft] yang
///   kecoklatan-plum supaya kontrasnya lembut tapi tetap terbaca.
class AppColors {
  AppColors._();

  // --- Pink utama ---
  static const primary = Color(0xFFFF7EB3); // bubblegum
  static const primaryDeep = Color(0xFFF0559A); // gradient & state pressed
  static const primarySoft = Color(0xFFFFD3E4); // fill lembut
  static const primaryTint = Color(0xFFFFEAF3); // fill paling lembut

  // --- Aksen pastel ---
  static const lavender = Color(0xFFC9A7FF);
  static const mint = Color(0xFF9FE8D3);
  static const lemon = Color(0xFFFFE29A);
  static const peach = Color(0xFFFFC4A3);
  static const sky = Color(0xFFA9D8FF);

  // --- Latar & permukaan ---
  static const bg = Color(0xFFFFF6FA);
  static const bgAlt = Color(0xFFFCEDF6);
  static const surface = Color(0xFFFFFFFF);
  static const border = Color(0xFFFFD9E7);

  // --- Teks ---
  static const text = Color(0xFF6B4257);
  static const textSoft = Color(0xFF9C7A8C);
  static const textFaint = Color(0xFFC9AEBC);

  // --- Status (versi pastel, bukan merah/hijau menyala) ---
  static const success = Color(0xFF5FC9A0);
  static const danger = Color(0xFFFF7A8A);
  static const info = Color(0xFFB49BFF);
  static const star = Color(0xFFFFC24B);

  /// Gradient tombol & elemen utama.
  static const List<Color> primaryGradient = [
    Color(0xFFFF9DC4),
    Color(0xFFFF6FA8),
  ];

  /// Gradient latar belakang halaman.
  static const List<Color> pageGradient = [
    Color(0xFFFFF3F9),
    Color(0xFFFDECF6),
    Color(0xFFF6ECFF),
  ];

  /// Bayangan lembut kemerahan (bukan abu-abu) supaya tetap terasa manis.
  static const shadow = Color(0x22FF7EB3);
  static const shadowStrong = Color(0x33FF6FA8);

  /// Alias lama supaya kode yang belum diperbarui tidak langsung pecah.
  static const accent = lavender;

  /// Warna pastel bergiliran untuk chip/ikon kategori.
  static const List<Color> pastelCycle = [
    primary,
    lavender,
    mint,
    peach,
    sky,
    lemon,
  ];

  static Color pastelFor(int seed) =>
      pastelCycle[seed.abs() % pastelCycle.length];
}
