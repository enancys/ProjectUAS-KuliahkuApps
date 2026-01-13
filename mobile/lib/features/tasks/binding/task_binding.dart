import 'package:get/get.dart';
import '../controller/tasks_controller.dart';
import '../../courses/controller/course_controller.dart';

class TaskBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TaskController>(() => TaskController());
    Get.lazyPut<CourseController>(() => CourseController());
  }
}
