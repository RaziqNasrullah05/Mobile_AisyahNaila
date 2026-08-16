import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:myshop/core/theme/app_theme.dart';
import 'package:myshop/core/values/app_colors.dart';
import 'package:myshop/core/widgets/kawaii_background.dart';
import 'package:myshop/core/widgets/kawaii_button.dart';
import 'package:myshop/core/widgets/kawaii_motion.dart';

/// Kerangka halaman standar Cutie Shop.
///
/// Menggabungkan tiga hal yang sebelumnya diulang di tiap halaman:
/// 1. [KawaiiBackground] (gradient + taburan melayang),
/// 2. AppBar transparan tanpa bayangan — judul memakai font display dan
///    tombol kembali berbentuk bulat lembut, bukan panah polos Material,
/// 3. `extendBodyBehindAppBar` supaya latar mengalir sampai ke atas layar.
class KawaiiScaffold extends StatelessWidget {
  const KawaiiScaffold({
    super.key,
    required this.body,
    this.title,
    this.titleWidget,
    this.actions,
    this.showBack = true,
    this.emoji,
    this.floatingActionButton,
    this.bottom,
    this.animateBackground = true,
  });

  final Widget body;
  final String? title;
  final Widget? titleWidget;
  final List<Widget>? actions;
  final bool showBack;
  final String? emoji;
  final Widget? floatingActionButton;

  /// Widget yang menempel di bawah AppBar (mis. TabBar kustom).
  final PreferredSizeWidget? bottom;
  final bool animateBackground;

  @override
  Widget build(BuildContext context) {
    // KawaiiBackground dipasang DI LUAR Scaffold (bukan sebagai body-nya).
    // Dengan begitu gradient + taburan tetap terlihat di belakang AppBar
    // yang transparan, TANPA perlu extendBodyBehindAppBar -- jadi konten
    // body tidak ikut tertimpa AppBar saat di-scroll ke paling atas.
    return KawaiiBackground(
      animate: animateBackground,
      child: Scaffold(
        backgroundColor: Colors.transparent,
        appBar: AppBar(
          automaticallyImplyLeading: false,
          toolbarHeight: 62,
          leading: showBack
              ? Padding(
                  padding: const EdgeInsets.only(left: 14, top: 8, bottom: 8),
                  child: KawaiiIconButton(
                    icon: Icons.arrow_back_ios_new_rounded,
                    tooltip: 'Kembali',
                    onTap: () => Get.back(),
                  ),
                )
              : null,
          leadingWidth: showBack ? 62 : 0,
          title: titleWidget ??
              (title == null
                  ? null
                  : FadeSlideIn(
                      offsetY: -8,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          if (emoji != null) ...[
                            Text(emoji!, style: const TextStyle(fontSize: 18)),
                            const SizedBox(width: 7),
                          ],
                          Flexible(
                            child: Text(
                              title!,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontFamily: AppTheme.fontDisplay,
                                fontSize: 21,
                                fontWeight: FontWeight.w800,
                                color: AppColors.text,
                              ),
                            ),
                          ),
                        ],
                      ),
                    )),
          actions: actions == null
              ? null
              : [
                  ...actions!,
                  const SizedBox(width: 14),
                ],
          bottom: bottom,
        ),
        floatingActionButton: floatingActionButton,
        body: SafeArea(top: false, child: body),
      ),
    );
  }
}

/// TabBar bergaya "segmented pill" — dua pilihan di dalam satu kapsul
/// putih, indikator pink bergeser halus. Menggantikan TabBar bawaan yang
/// hanya punya garis bawah tipis.
class KawaiiTabBar extends StatelessWidget implements PreferredSizeWidget {
  const KawaiiTabBar({super.key, required this.tabs});

  final List<String> tabs;

  @override
  Size get preferredSize => const Size.fromHeight(62);

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 0, 20, 14),
      child: Container(
        height: 48,
        padding: const EdgeInsets.all(5),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: AppRadius.rPill,
          border: Border.all(color: AppColors.border, width: 1.4),
          boxShadow: AppShadows.tiny,
        ),
        child: TabBar(
          dividerColor: Colors.transparent,
          indicatorSize: TabBarIndicatorSize.tab,
          splashBorderRadius: AppRadius.rPill,
          indicator: const BoxDecoration(
            gradient: LinearGradient(colors: AppColors.primaryGradient),
            borderRadius: BorderRadius.all(Radius.circular(AppRadius.pill)),
            boxShadow: AppShadows.tiny,
          ),
          labelColor: Colors.white,
          unselectedLabelColor: AppColors.textSoft,
          labelStyle: const TextStyle(
            fontFamily: AppTheme.fontBody,
            fontSize: 14,
            fontWeight: FontWeight.w700,
          ),
          unselectedLabelStyle: const TextStyle(
            fontFamily: AppTheme.fontBody,
            fontSize: 14,
            fontWeight: FontWeight.w600,
          ),
          tabs: [for (final t in tabs) Tab(height: 38, text: t)],
        ),
      ),
    );
  }
}
