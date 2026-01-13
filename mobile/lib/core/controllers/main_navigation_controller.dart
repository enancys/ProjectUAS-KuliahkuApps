import 'package:get/get.dart';

class MainNavigationController extends GetxController {
  var index = 1.obs; // default: Home

  void changeIndex(int i) {
    index.value = i;
  }
}
