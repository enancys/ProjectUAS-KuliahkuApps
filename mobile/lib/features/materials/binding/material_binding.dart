// material_binding.dart
import 'package:get/get.dart';
import '../controller/material_controller.dart';

class MaterialBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<MaterialController>(() => MaterialController());
  }
}
