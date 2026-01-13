import 'package:flutter/material.dart';
import 'package:kuliahku_app/core/services/api_service.dart';
import 'package:kuliahku_app/features/auth/view/register_page.dart';
import 'package:get/get.dart';

import 'package:kuliahku_app/features/courses/binding/course_binding.dart';
import 'package:kuliahku_app/features/home/binding/home_binding.dart';
import 'package:kuliahku_app/features/materials/binding/material_binding.dart';
import 'package:kuliahku_app/features/materials/view/detail_material_page.dart';
import 'package:kuliahku_app/features/materials/view/my_materials_page.dart';
import 'package:kuliahku_app/features/schedule/binding/schedule_binding.dart';

import 'package:kuliahku_app/features/courses/view/courses_page.dart';
import 'package:kuliahku_app/features/profile/view/profile_page.dart';
import 'package:kuliahku_app/features/schedule/view/schedule_page.dart';
import 'package:kuliahku_app/features/tasks/binding/task_binding.dart';
import 'package:kuliahku_app/features/tasks/view/tasks_page.dart';
import 'package:kuliahku_app/features/materials/view/material_page.dart';

import 'core/config/app_routes.dart';
import 'features/auth/view/login_page.dart';
import 'features/auth/view/splash_page.dart';


import 'features/menu/view/bottom_nav_page.dart';

import 'package:flutter/services.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  ApiService.init();

  

  SystemChrome.setSystemUIOverlayStyle(
    const SystemUiOverlayStyle(
      systemNavigationBarColor: Colors.white, // warna navbar HP
      systemNavigationBarIconBrightness: Brightness.dark, // icon hitam
      statusBarColor: Colors.transparent,
      statusBarIconBrightness: Brightness.dark,
    ),
  );

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return GetMaterialApp(
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splash,
      defaultTransition: Transition.cupertino,
      transitionDuration: Duration(milliseconds: 400),
      getPages: [
        GetPage(name: AppRoutes.splash, page: () => const SplashPage()),
        GetPage(name: AppRoutes.login, page: () => LoginPage()),
        GetPage(name: AppRoutes.register, page: () => RegisterPage()),
        GetPage(
          name: AppRoutes.main,
          page: () => BottomNavPage(),
          binding: HomeBinding(),
        ),

        GetPage(name: AppRoutes.profile, page: () => ProfilePage()),
        GetPage(
          name: AppRoutes.schedules,
          page: () => SchedulePage(),
          binding: ScheduleBinding(),
        ),
        GetPage(
          name: AppRoutes.courses,
          page: () => CoursePage(),
          binding: CourseBinding(),
        ),
        GetPage(
          name: AppRoutes.tasks,
          page: () => TaskPage(),
          binding: TaskBinding(),
        ),
        GetPage(
          name: AppRoutes.materials,
          page: () => MaterialsPage(),
          binding: MaterialBinding(),
        ),
        GetPage(
          name: AppRoutes.myMaterials,
          page: () => MyMaterialsPage(),
          binding: MaterialBinding(),
        ),
        GetPage(
          name: AppRoutes.materialDetail,
          page: () => DetailMaterialPage(),
          binding: MaterialBinding(),
        ),
      ],
    );
  }
}
