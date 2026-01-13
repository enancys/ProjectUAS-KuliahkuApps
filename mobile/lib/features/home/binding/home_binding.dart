import 'package:get/get.dart';
import '../../schedule/controller/schedule_controller.dart';
import '../../profile/controller/profile_controller.dart';
import '../../tasks/controller/tasks_controller.dart';
import '../../../core/controllers/main_navigation_controller.dart';

class HomeBinding extends Bindings {
  @override
  void dependencies() {
    Get.put(MainNavigationController());
    Get.put(ScheduleController());
    Get.put(ProfileController());
    Get.put(TaskController());
  }
}
