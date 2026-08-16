import 'package:flutter/material.dart';
import 'package:myshop/core/values/app_colors.dart';

/// Ukuran sudut membulat standar Cutie Shop.
///
/// Kunci "tidak terlihat seperti Flutter bawaan" ada di sini: Material
/// default memakai sudut 4–12 dan sudut kotak di banyak komponen.
/// Cutie Shop memakai sudut yang jauh lebih besar (18–32) plus bentuk
/// pil penuh untuk tombol/chip/input.
class AppRadius {
  AppRadius._();

  static const double sm = 14;
  static const double md = 20;
  static const double lg = 26;
  static const double xl = 32;
  static const double pill = 999;

  static BorderRadius get rSm => BorderRadius.circular(sm);
  static BorderRadius get rMd => BorderRadius.circular(md);
  static BorderRadius get rLg => BorderRadius.circular(lg);
  static BorderRadius get rXl => BorderRadius.circular(xl);
  static BorderRadius get rPill => BorderRadius.circular(pill);
}

/// Bayangan lembut berwarna pink (bukan abu-abu Material default).
class AppShadows {
  AppShadows._();

  static const List<BoxShadow> soft = [
    BoxShadow(color: AppColors.shadow, blurRadius: 18, offset: Offset(0, 8)),
  ];

  static const List<BoxShadow> lifted = [
    BoxShadow(
      color: AppColors.shadowStrong,
      blurRadius: 24,
      offset: Offset(0, 12),
    ),
  ];

  static const List<BoxShadow> tiny = [
    BoxShadow(color: AppColors.shadow, blurRadius: 10, offset: Offset(0, 4)),
  ];
}

class AppTheme {
  AppTheme._();

  /// Font judul (gemuk, membulat) & font isi (rounded, mudah dibaca).
  /// Keduanya di-bundle di assets/fonts, jadi tidak butuh koneksi.
  static const String fontDisplay = 'Baloo2';
  static const String fontBody = 'Quicksand';

  static ThemeData get lightTheme {
    final scheme =
        ColorScheme.fromSeed(
          seedColor: AppColors.primary,
          brightness: Brightness.light,
        ).copyWith(
          primary: AppColors.primary,
          onPrimary: Colors.white,
          secondary: AppColors.lavender,
          onSecondary: Colors.white,
          tertiary: AppColors.mint,
          surface: AppColors.surface,
          onSurface: AppColors.text,
          error: AppColors.danger,
          onError: Colors.white,
          outline: AppColors.border,
        );

    return ThemeData(
      useMaterial3: true,
      colorScheme: scheme,
      scaffoldBackgroundColor: AppColors.bg,
      fontFamily: fontBody,
      textTheme: _textTheme,

      // Ripple abu-abu Material bikin kesan "jadul"/kaku. Diganti
      // dengan highlight pink super tipis; efek tekan yang sebenarnya
      // dikerjakan animasi Bouncy (skala mengecil) di widget kustom.
      splashColor: AppColors.primaryTint,
      highlightColor: AppColors.primaryTint,
      splashFactory: InkRipple.splashFactory,

      appBarTheme: const AppBarTheme(
        backgroundColor: Colors.transparent,
        surfaceTintColor: Colors.transparent,
        foregroundColor: AppColors.text,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: true,
        titleTextStyle: TextStyle(
          fontFamily: fontDisplay,
          fontSize: 22,
          fontWeight: FontWeight.w800,
          color: AppColors.text,
          letterSpacing: 0.2,
        ),
      ),

      iconTheme: const IconThemeData(color: AppColors.primaryDeep, size: 22),

      dividerTheme: const DividerThemeData(
        color: AppColors.border,
        thickness: 1,
        space: 24,
      ),

      progressIndicatorTheme: const ProgressIndicatorThemeData(
        color: AppColors.primary,
        circularTrackColor: AppColors.primaryTint,
      ),

      listTileTheme: ListTileThemeData(
        iconColor: AppColors.primaryDeep,
        textColor: AppColors.text,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
      ),

      switchTheme: SwitchThemeData(
        thumbColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? Colors.white
              : AppColors.textFaint,
        ),
        trackColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : AppColors.primaryTint,
        ),
        trackOutlineColor: WidgetStateProperty.all(AppColors.border),
      ),

      checkboxTheme: CheckboxThemeData(
        fillColor: WidgetStateProperty.resolveWith(
          (s) => s.contains(WidgetState.selected)
              ? AppColors.primary
              : Colors.white,
        ),
        checkColor: WidgetStateProperty.all(Colors.white),
        side: const BorderSide(color: AppColors.primarySoft, width: 2),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),

      popupMenuTheme: PopupMenuThemeData(
        color: Colors.white,
        surfaceTintColor: Colors.white,
        elevation: 8,
        shadowColor: AppColors.shadow,
        shape: RoundedRectangleBorder(borderRadius: AppRadius.rMd),
        textStyle: const TextStyle(
          fontFamily: fontBody,
          fontWeight: FontWeight.w600,
          color: AppColors.text,
        ),
      ),

      bottomSheetTheme: const BottomSheetThemeData(
        backgroundColor: Colors.white,
        surfaceTintColor: Colors.white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.vertical(top: Radius.circular(AppRadius.xl)),
        ),
      ),

      snackBarTheme: const SnackBarThemeData(
        // Tampilan asli snackbar dimatikan total (transparan & tanpa
        // bayangan) karena AppNotify menggambar kartunya sendiri.
        backgroundColor: Colors.transparent,
        elevation: 0,
        behavior: SnackBarBehavior.floating,
      ),

      // Tombol default hanya jadi jaring pengaman; tombol utama di
      // seluruh app memakai KawaiiButton.
      elevatedButtonTheme: ElevatedButtonThemeData(
        style: ElevatedButton.styleFrom(
          backgroundColor: AppColors.primary,
          foregroundColor: Colors.white,
          elevation: 0,
          padding: const EdgeInsets.symmetric(horizontal: 22, vertical: 14),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.rPill),
          textStyle: const TextStyle(
            fontFamily: fontBody,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),

      textButtonTheme: TextButtonThemeData(
        style: TextButton.styleFrom(
          foregroundColor: AppColors.primaryDeep,
          padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 12),
          shape: RoundedRectangleBorder(borderRadius: AppRadius.rPill),
          textStyle: const TextStyle(
            fontFamily: fontBody,
            fontWeight: FontWeight.w700,
            fontSize: 15,
          ),
        ),
      ),
    );
  }

  static const TextTheme _textTheme = TextTheme(
    displayLarge: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 38,
      fontWeight: FontWeight.w800,
      color: AppColors.text,
      height: 1.15,
    ),
    displayMedium: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 30,
      fontWeight: FontWeight.w800,
      color: AppColors.text,
      height: 1.2,
    ),
    headlineMedium: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 24,
      fontWeight: FontWeight.w800,
      color: AppColors.text,
    ),
    titleLarge: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 20,
      fontWeight: FontWeight.w800,
      color: AppColors.text,
    ),
    titleMedium: TextStyle(
      fontFamily: fontDisplay,
      fontSize: 17,
      fontWeight: FontWeight.w600,
      color: AppColors.text,
    ),
    bodyLarge: TextStyle(
      fontFamily: fontBody,
      fontSize: 15,
      fontWeight: FontWeight.w500,
      color: AppColors.text,
      height: 1.45,
    ),
    bodyMedium: TextStyle(
      fontFamily: fontBody,
      fontSize: 14,
      fontWeight: FontWeight.w500,
      color: AppColors.text,
      height: 1.45,
    ),
    bodySmall: TextStyle(
      fontFamily: fontBody,
      fontSize: 12.5,
      fontWeight: FontWeight.w500,
      color: AppColors.textSoft,
      height: 1.4,
    ),
    labelLarge: TextStyle(
      fontFamily: fontBody,
      fontSize: 14,
      fontWeight: FontWeight.w700,
      color: AppColors.text,
    ),
  );
}
