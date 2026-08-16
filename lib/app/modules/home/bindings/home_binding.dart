import 'package:get/get.dart';
import 'package:myshop/app/modules/home/controllers/home_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    // CategoryController & ProductController sudah permanent (di-put di
    // main.dart), jadi cukup daftarkan HomeController saja di sini.
    Get.lazyPut<HomeController>(() => HomeController());
  }
}
