# Cutie Shop — Catatan Redesign (v1.1.0)

Paket ini berisi **hanya file yang berubah & file baru** dari proyek
`myshop`. Salin isi paket ini menimpa folder proyek kamu (struktur
foldernya sudah sama persis), lalu:

```bash
flutter pub get
flutter analyze     # jalankan dulu sebelum run
flutter run
```

---

## 1. File BARU (18)

### Aset font — `assets/fonts/` (9 file)
| File | Keterangan |
|---|---|
| `Baloo2-400.ttf`, `Baloo2-600.ttf`, `Baloo2-800.ttf` | Font judul (gemuk & membulat) |
| `Quicksand-400/500/600/700.ttf` | Font isi (rounded, mudah dibaca) |
| `OFL-Baloo2.txt`, `OFL-Quicksand.txt` | Teks lisensi SIL OFL 1.1 (wajib ikut disertakan) |

Sumber: Google Fonts. File variable font aslinya di-*instance* ke bobot
statis lalu di-*subset* ke Latin saja → total hanya ~310 KB untuk 7 varian
(aslinya 808 KB untuk 2 file). Sengaja **di-bundle**, bukan lewat package
`google_fonts` yang mengunduh saat runtime, supaya app tetap 100% offline.

### Komponen UI — `lib/core/widgets/` (9 file)
| File | Isi |
|---|---|
| `kawaii_shapes.dart` | Path dasar: hati, sparkle, bintang + helper `drawSoft()` untuk menumpulkan sudut |
| `kawaii_motion.dart` | `FadeSlideIn`, `PopIn`, `Bouncy`, `Floaty`, `Wobble`, `HeartBeat` |
| `kawaii_mascot.dart` | Maskot **Mochi** (`CustomPainter`, 7 ekspresi) + `KawaiiLogo` |
| `kawaii_background.dart` | Gradient + gumpalan radial + taburan hati melayang |
| `kawaii_scaffold.dart` | `KawaiiScaffold` (kerangka halaman) + `KawaiiTabBar` (segmented pill) |
| `kawaii_surface.dart` | `KawaiiCard`, `KawaiiSectionTitle`, `KawaiiBadge`, `KawaiiRating` |
| `kawaii_button.dart` | `KawaiiButton` (+ `.danger`), `KawaiiGhostButton`, `KawaiiIconButton` |
| `kawaii_field.dart` | `KawaiiField`, `KawaiiDropdown` |
| `kawaii_chip.dart` | `KawaiiChip` (chip filter dengan status terpilih) |
| `kawaii_feedback.dart` | `KawaiiLoader` (tiga hati memantul), `KawaiiEmpty` |

---

## 2. File yang DIUBAH (20)

### Fondasi
| File | Perubahan |
|---|---|
| `pubspec.yaml` | Deskripsi → Cutie Shop, versi `1.1.0+2`, deklarasi 2 keluarga font. **Tidak ada dependency baru.** |
| `lib/main.dart` | `title: 'Cutie Shop'`, transisi halaman `Transition.fadeIn` 280 ms, `super.key` |
| `lib/core/values/app_colors.dart` | Ditulis ulang: palet kawaii pink + pastel + `pastelFor()` |
| `lib/core/theme/app_theme.dart` | Ditulis ulang: `AppRadius`, `AppShadows`, `ColorScheme` pink, `TextTheme` 2 font |
| `lib/core/utils/app_notify.dart` | Kartu notifikasi bermaskot. **Mekanisme `ScaffoldMessenger` tidak disentuh** |

### Controller (hanya lapisan dialog & teks notifikasi)
| File | Perubahan |
|---|---|
| `auth_controller.dart` | Dialog "Login Diperlukan" → `KawaiiDialog` |
| `category_controller.dart` | 2 dialog → `KawaiiDialog`, teks notifikasi diperlucu |
| `product_controller.dart` | + `activeCategoryId` (untuk menandai chip aktif), dialog hapus → `KawaiiDialog` |
| `settings_controller.dart` | 3 dialog (jadi admin / keluar admin / logout) → `KawaiiDialog` |

> Guard `_isBusy` / `_isDialogBusy` dan pola
> `Get.dialog(PopScope(canPop: false, ...), barrierDismissible: false)`
> **tidak diubah sama sekali** — perbaikan race condition yang sudah ada
> tetap utuh, yang berganti cuma tampilannya.

### View (7 file, ditulis ulang tampilannya)
| File | Sorotan |
|---|---|
| `home_view.dart` | Kartu sapaan, search kapsul, chip kategori aktif bergradient, grid kartu produk + badge stok |
| `login_view.dart` | Maskot hero, checkbox "Ingat saya" kustom, isian masuk berurutan |
| `register_view.dart` | Maskot `love`, 3 isian bertahap |
| `product_detail_view.dart` | Foto berbingkai, badge kategori/stok, harga dalam kapsul gradient |
| `product_view.dart` | Tab pill, kartu daftar + 2 tombol bulat, form dengan area gambar besar |
| `category_view.dart` | Tab pill, avatar huruf berwarna pastel bergiliran |
| `settings_view.dart` | Kartu profil gradient, menu admin berikon pastel |

### Dokumentasi
| File | Perubahan |
|---|---|
| `README.md` | Judul → Cutie Shop, bagian **Desain & Tema** + **Rebranding** |
| `CONTEXT.md` | Bagian **Konvensi UI** (wajib pakai komponen `kawaii_*`) + larangan baru |

---

## 3. Yang TIDAK berubah

`db_helper.dart`, semua model, `currency_util.dart`, `image_util.dart`,
`password_util.dart`, `app_routes.dart`, `app_pages.dart`, semua binding,
dan `home_controller.dart`. Skema database, alur auth, dan logika CRUD
sama persis seperti sebelumnya.

---

## 4. Dua langkah manual yang masih perlu kamu kerjakan

1. **Label di launcher.** Folder `android/` & `ios/` tidak ada di zip yang
   kamu kirim, jadi belum bisa disentuh:
   - `android/app/src/main/AndroidManifest.xml` → `android:label="Cutie Shop"`
   - `ios/Runner/Info.plist` → `CFBundleDisplayName` = `Cutie Shop`

2. **(Opsional) Nama paket Dart.** Masih `myshop` — semua
   `import 'package:myshop/...'` sengaja dibiarkan karena tidak berpengaruh
   ke tampilan sama sekali dan hanya akan mengaburkan diff redesign.
   Kalau mau diganti: ubah `name:` di `pubspec.yaml`, lalu cari-ganti
   `package:myshop/` → `package:cutie_shop/` di seluruh proyek.

---

## 5. Catatan verifikasi

Kode ini **belum dijalankan `flutter analyze`** karena container tempat
saya bekerja tidak punya Flutter SDK. Yang sudah dicek manual: keseimbangan
kurung di semua file, kelengkapan import antar-file, dan promosi tipe
null-safety di titik yang rawan.

Satu hal yang sengaja dihindari sebagai jaga-jaga: `CardTheme`,
`DialogTheme`, `TabBarTheme`, dan `InputDecorationTheme` **tidak dipakai**
di `ThemeData`. Nama kelas ini berubah-ubah antar versi Flutter
(`...Theme` vs `...ThemeData`) dan sering bikin build gagal di SDK baru —
gaya komponennya sudah ditangani widget kustom di `lib/core/widgets/`.
