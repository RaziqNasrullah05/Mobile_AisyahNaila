# CONTEXT.md — Preferensi Kerja untuk Proyek MyShop

Dokumen ini berisi preferensi & konvensi khusus proyek **MyShop**
(project Flutter baru, terpisah dari `mygudang`).

## Cara Pengiriman Update

- **Kirim hanya file yang berubah**, bukan zip proyek penuh, kecuali
  memang diminta zip lengkap (misal setup awal / clone baru). Ini
  preferensi umum berlaku di semua proyek, bukan hanya MyShop.
- Sebutkan file mana saja yang diubah + ringkasan perubahannya.

## Gaya & Struktur Kode (khusus MyShop — beda dari mygudang!)

- **Bahasa penamaan database:** MyShop pakai **Bahasa Inggris** penuh
  untuk nama tabel/kolom (`users`, `categories`, `products`, `name`,
  `price`, `category_id`, dst) — **bukan** Bahasa Indonesia seperti di
  `mygudang`. Ini keputusan sadar khusus project ini, jangan disamakan
  otomatis dengan proyek lain.
- **Label UI** tetap Bahasa Indonesia meski nama field-nya Inggris
  (mis. kolom `price` ditampilkan sebagai "Harga" dengan format Rupiah).
- **State management:** GetX, pola modular per-fitur di
  `lib/app/modules/<nama_modul>/` (`bindings/`, `controllers/`, `views/`).
- **Layering: 2 layer saja** — `Controller` → `DbHelper` langsung.
  **Tidak ada layer Repository terpisah.** Jangan tambahkan folder
  `repositories/` kalau tidak diminta eksplisit.
- **Database:** Full SQLite lokal (sqflite), tidak ada backend
  server/API. Semua logika data terpusat di
  `lib/app/data/providers/db_helper.dart`.
- **Auth:** Role admin nempel ke akun (kolom `is_admin` di tabel
  `users`), bukan flag lokal per-device. Toggle admin di halaman
  Pengaturan cukup konfirmasi Ya/Tidak tanpa PIN tambahan (tugas kuliah,
  bukan produksi). "Ingat saya" artinya sesi tetap aktif sampai logout
  manual, bukan re-login tiap buka app.
- **Password:** Selalu di-hash (SHA-256 via package `crypto`), tidak
  pernah disimpan plain text.
- **Gambar produk:** Lewat `image_picker`, validasi ekstensi
  (jpg/jpeg/png/webp) & ukuran maks 2MB, lalu **disalin ke folder
  permanen** (application documents directory) — jangan simpan path
  cache/temp langsung karena bisa hilang sewaktu-waktu.
- **Hapus kategori:** Jangan pakai `ON DELETE CASCADE` yang otomatis
  menghapus produk terkait. Selalu cek jumlah produk dulu
  (`countProductsByCategory`), tampilkan konfirmasi, dan arahkan admin
  ke halaman Produk (terfilter) untuk pembersihan manual jika kategori
  masih terisi.
- **Rating produk:** Mock, disimpan sebagai kolom (`rating`) supaya
  konsisten tiap dibuka — bukan angka acak yang di-generate ulang tiap
  render. Digenerate sekali saat produk dibuat, dipertahankan saat update.
- **Controller lintas-halaman wajib permanent.** `AuthController`,
  `CategoryController`, `ProductController` di-`Get.put(..., permanent:
  true)` di `main.dart`, **bukan** `lazyPut` dengan `fenix: true`.
  Alasan: controller ini disimpan sebagai field `final` di controller
  lain (mis. `HomeController` menyimpan `productController` sekali saat
  dibuat). Kalau didaftarkan lewat `fenix: true`, GetX bisa dispose
  instance lama saat halaman yang memakainya (`GetView`) ditutup, lalu
  membuat instance baru saat dibutuhkan lagi — sementara controller lain
  masih memegang referensi ke instance LAMA yang sudah disposed
  (termasuk `TextEditingController` di dalamnya) → crash "used after
  being disposed". Kalau nanti nambah controller baru yang dipakai
  lintas modul/disimpan sebagai field di controller lain, jadikan
  permanent juga, jangan pakai fenix.

## Konvensi UI (setelah redesign Cutie Shop)

- **Jangan pakai widget Material mentah** untuk elemen utama. Gunakan
  komponen di `lib/core/widgets/`: `KawaiiScaffold` (bukan `Scaffold`
  + `AppBar` langsung), `KawaiiButton`/`KawaiiGhostButton` (bukan
  `ElevatedButton`/`TextButton`), `KawaiiField`/`KawaiiDropdown` (bukan
  `TextField`/`DropdownButtonFormField` polos), `KawaiiCard` (bukan
  `Card`), `KawaiiDialog` (bukan `AlertDialog`), `KawaiiEmpty` &
  `KawaiiLoader` (bukan teks polos & `CircularProgressIndicator`).
- **Warna selalu lewat `AppColors`**, radius lewat `AppRadius`, bayangan
  lewat `AppShadows`. Jangan menulis `Color(0x...)` langsung di view.
- **Teks jangan hitam murni.** Pakai `AppColors.text`/`textSoft`/`textFaint`.
- **Font:** judul `AppTheme.fontDisplay` (Baloo2), isi `AppTheme.fontBody`
  (Quicksand). Keduanya di-bundle lokal — jangan tambah `google_fonts`.
- **Animasi cukup pakai primitif di `kawaii_motion.dart`.** Jangan
  menambah package animasi (flutter_animate, lottie, rive) tanpa diminta;
  app ini offline-only dan dependency-nya dijaga minimal.
- **Nada teks UI ramah & santai** ("Yeay!", "Aduh", "yuk", "ya~"), tapi
  tetap Bahasa Indonesia yang benar dan informatif — jangan sampai pesan
  error kehilangan isi teknisnya.
- **Dialog konfirmasi tetap memakai pola lama**
  `Get.dialog(PopScope(canPop: false, child: KawaiiDialog(...)), barrierDismissible: false)`
  beserta guard `_isBusy`/`_isDialogBusy` di controller. Yang boleh
  berubah cuma tampilannya; jangan sentuh mekanisme anti-race-condition-nya.
- **`AppNotify` tetap berbasis `ScaffoldMessenger`**, bukan `Get.snackbar`
  (alasan lengkapnya ada di komentar `app_notify.dart`).

## Hal yang Perlu Dihindari

- Jangan tambahkan dependency HTTP/API/backend server.
- Jangan tambahkan layer Repository tanpa diminta eksplisit.
- Jangan simpan password plain text.
- Jangan hapus kategori yang masih punya produk tanpa konfirmasi &
  pengecekan lebih dulu.
- Jangan simpan gambar produk di path cache/temp picker langsung.
- Jangan menambah package animasi/ikon/font pihak ketiga tanpa diminta.
- Jangan memakai `CardTheme`/`DialogTheme`/`TabBarTheme`/`InputDecorationTheme`
  di `ThemeData`. Nama kelas ini berubah-ubah antar versi Flutter
  (`...Theme` vs `...ThemeData`) dan pernah bikin build gagal; gaya
  komponen sudah ditangani widget kustom di `lib/core/widgets/`.

## Riwayat Keputusan Penting

- **Migrasi mygudang (hybrid SQLite+MySQL) → full SQLite** menjadi
  referensi awal, tapi MyShop dibangun sebagai **proyek Flutter baru
  dari nol**, bukan lanjutan/fork dari mygudang — jadi konvensi
  penamaan & sebagian struktur sengaja berbeda (lihat di atas).
