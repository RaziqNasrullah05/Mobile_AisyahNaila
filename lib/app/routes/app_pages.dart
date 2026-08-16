import 'package:get/get.dart';
import 'app_routes.dart';
import '../modules/home/bindings/home_binding.dart';
import '../modules/home/views/home_view.dart';
import '../modules/auth/views/login_view.dart';
import '../modules/auth/views/register_view.dart';
import '../modules/category/views/category_view.dart';
import '../modules/product/views/product_view.dart';
import '../modules/product/views/product_detail_view.dart';
import '../modules/settings/bindings/settings_binding.dart';
import '../modules/settings/views/settings_view.dart';

class AppPages {
  static const INITIAL = Routes.home;

  // Catatan: AuthController, CategoryController, dan ProductController
  // bersifat permanent (di-put di main.dart sebelum runApp), jadi
  // tidak perlu binding khusus untuk halaman login/register/category/
  // product/productDetail -- Get.find() akan langsung menemukan
  // instance yang sudah ada.
  static final routes = [
    GetPage(name: Routes.home, page: () => const HomeView(), binding: HomeBinding()),
    GetPage(name: Routes.login, page: () => const LoginView()),
    GetPage(name: Routes.register, page: () => const RegisterView()),
    GetPage(name: Routes.settings, page: () => const SettingsView(), binding: SettingsBinding()),
    GetPage(name: Routes.category, page: () => const CategoryView()),
    GetPage(name: Routes.product, page: () => const ProductView()),
    GetPage(name: Routes.productDetail, page: () => const ProductDetailView()),
  ];
}
