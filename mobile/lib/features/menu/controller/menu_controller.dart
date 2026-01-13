import 'package:get/get.dart';
import '../model/menu_model.dart';

class MenusController extends GetxController {
  var currentIndex = 0.obs;

  final menus = <MenuModel>[
    MenuModel(title: 'Home', icon: 'home'),
    MenuModel(title: 'Tugas', icon: 'task'),
    MenuModel(title: 'Jadwal', icon: 'schedule'),
    MenuModel(title: 'Profil', icon: 'person'),
  ].obs;

  void changeTab(int index) {
    currentIndex.value = index;
  }
}
