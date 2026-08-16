# Cutie Shop

> Sebelumnya bernama *MyShop*. Nama paket Dart internal masih `myshop`
> (lihat catatan di bagian **Rebranding** di bawah).

Aplikasi mobile katalog produk berbasis Flutter (GetX) dengan database
lokal **SQLite (sqflite)**, bertema **kawaii pink pastel**. Mendukung dua peran pengguna dalam satu akun:
**Pelanggan** (lihat katalog, cari, filter) dan **Admin** (kelola kategori
& produk), dengan sistem login/register sendiri.

## Fitur

- **Autentikasi** — Register, Login (dengan "Ingat saya"), Logout manual.
- **Guest Browsing** — Katalog produk bisa di-scroll tanpa login. Aksi
  lain (cari, filter kategori, buka detail produk) memicu dialog login.
- **Mode Admin** — Toggle "Anda adalah Admin?" di halaman Pengaturan
  (dengan konfirmasi), tersimpan di akun (kolom `is_admin` pada tabel
  `users`), bukan sekadar flag lokal perangkat.
- **Kelola Kategori** (Admin) — CRUD kategori. Hapus kategori yang masih
  punya produk akan ditolak dan diarahkan ke halaman Produk (sudah
  terfilter) untuk pembersihan manual terlebih dahulu.
- **Kelola Produk** (Admin) — CRUD produk lengkap dengan upload gambar
  (galeri, format JPG/JPEG/PNG/WEBP, maks 2MB), harga, stok, deskripsi,
  dan kategori.
- **Detail Produk** — Gambar, harga (format Rupiah), rating (mock,
  disimpan per produk), deskripsi, stok.

## Desain & Tema (Cutie Shop)

Tema visual sengaja dibangun agar **tidak terlihat seperti Flutter/Material
bawaan**. Ringkasan keputusan desainnya:

| Aspek | Material default | Cutie Shop |
|---|---|---|
| Warna | Teal + oranye, abu-abu | Pink pastel + lavender/mint/peach |
| Sudut | 4–12 px | 14–32 px, tombol/chip/input berbentuk kapsul |
| Bayangan | Abu-abu netral | Pink transparan (`AppColors.shadow`) |
| Font | Roboto | **Baloo 2** (judul) + **Quicksand** (isi) |
| Latar | Satu warna solid | Gradient + gumpalan + taburan hati melayang |
| Feedback tekan | Ripple abu-abu | Skala "mengempis" (`Bouncy`) |
| Kosong / loading | Teks polos & spinner | Maskot **Mochi** + tiga hati memantul |
| Dialog & notifikasi | AlertDialog / SnackBar polos | Kartu membulat + maskot berekspresi |

### Maskot "Mochi"

Maskot digambar penuh lewat `CustomPainter` (`lib/core/widgets/kawaii_mascot.dart`),
**bukan file gambar** — jadi tidak perlu aset PNG per-resolusi, warnanya
mengikuti palet, dan ukurannya bebas tanpa pecah. Ekspresinya menyesuaikan
konteks: `love` saat sukses, `sad` saat gagal/kosong, `wink` saat diminta
login, `wow` saat konfirmasi penting, `sleepy` untuk placeholder gambar.

### Font

Baloo 2 & Quicksand di-**bundle** di `assets/fonts/` (lisensi SIL OFL 1.1,
teks lisensi ikut disertakan) — bukan lewat package `google_fonts` yang
mengunduh saat runtime — supaya app tetap 100% offline. File TTF sudah
di-*subset* ke Latin saja (~310 KB total untuk 7 varian).

### Animasi

Semua animasi ditulis dengan `AnimationController`/`TweenAnimationBuilder`
bawaan Flutter di `lib/core/widgets/kawaii_motion.dart` — **tanpa package
animasi tambahan**. Primitifnya: `FadeSlideIn`, `PopIn`, `Bouncy`, `Floaty`,
`Wobble`, `HeartBeat`. Semua durasi di bawah ~600 ms agar terasa ringan,
dan efek berurutan (stagger) di daftar dibatasi 8 item pertama supaya item
ke-30 tidak muncul terlambat.

### Komponen kustom

`lib/core/widgets/` berisi kerangka UI yang dipakai semua halaman:
`KawaiiScaffold`, `KawaiiTabBar`, `KawaiiCard`, `KawaiiButton`,
`KawaiiGhostButton`, `KawaiiIconButton`, `KawaiiField`, `KawaiiDropdown`,
`KawaiiChip`, `KawaiiBadge`, `KawaiiRating`, `KawaiiDialog`, `KawaiiLoader`,
`KawaiiEmpty`, `KawaiiBackground`, `KawaiiMascot`, `KawaiiLogo`.

## Rebranding

- Nama tampilan app, judul, wordmark, dan seluruh teks UI sudah memakai
  **Cutie Shop**.
- **Nama paket Dart tetap `myshop`** (semua `import 'package:myshop/...'`
  tidak berubah). Ini disengaja: mengganti nama paket hanya menyentuh
  string import di setiap file tanpa efek apa pun ke tampilan, jadi
  ditunda supaya diff redesign tetap fokus. Kalau memang ingin diganti,
  cukup ubah `name:` di `pubspec.yaml` lalu cari-ganti
  `package:myshop/` → `package:cutie_shop/`.
- **Label di launcher perlu diubah manual** (folder `android/` & `ios/`
  tidak termasuk dalam paket ini):
  - `android/app/src/main/AndroidManifest.xml` → `android:label="Cutie Shop"`
  - `ios/Runner/Info.plist` → `CFBundleDisplayName` = `Cutie Shop`

## Arsitektur

- **State management:** GetX (`GetxController`, `Obx`, `GetMaterialApp`).
- **Struktur:** 2 layer — `Controller` memanggil `DbHelper` langsung
  (tanpa layer repository terpisah).
- **Database:** `lib/app/data/providers/db_helper.dart` — satu-satunya
  sumber data, berisi skema tabel & seluruh operasi CRUD.
- **Model:** `lib/app/data/models/` — `UserModel`, `CategoryModel`,
  `ProductModel`.
- **Konvensi penamaan:** tabel & kolom database pakai **Bahasa
  Inggris** (`users`, `categories`, `products`, `category_id`, dst),
  sedangkan label UI tetap **Bahasa Indonesia**.

## Skema Database

```
users
├── id         INTEGER PK AUTOINCREMENT
├── username   TEXT NOT NULL UNIQUE
├── password   TEXT NOT NULL   (hash SHA-256)
└── is_admin   INTEGER NOT NULL DEFAULT 0

categories
├── id     INTEGER PK AUTOINCREMENT
└── name   TEXT NOT NULL

products
├── id            INTEGER PK AUTOINCREMENT
├── name          TEXT NOT NULL
├── price         REAL NOT NULL
├── stock         INTEGER NOT NULL DEFAULT 0
├── description   TEXT
├── image         TEXT   (path file lokal, bukan URL)
├── rating        REAL NOT NULL DEFAULT 0   (mock, digenerate sekali saat dibuat)
└── category_id   INTEGER NOT NULL -> FK ke categories.id
```

Database (`myshop.db`) dan folder gambar produk (`product_images/`)
disimpan di application documents directory perangkat.

## Alur Akses

- Katalog (scroll) → bebas diakses tanpa login.
- Cari / filter kategori / buka detail produk → wajib login.
- Kelola Kategori & Kelola Produk → wajib login **dan** mode Admin aktif.
- Login dengan "Ingat saya" dicentang → sesi tetap aktif walau app
  ditutup-buka lagi, sampai user logout manual.

## Menjalankan Proyek

```bash
flutter pub get
flutter run
```

## Preferensi Kerja & Konvensi

Lihat [`CONTEXT.md`](./CONTEXT.md) untuk preferensi coding style,
konvensi proyek, dan cara meminta perubahan/update ke Claude.
