import 'package:get/get.dart';
import 'package:getx_template/app/modules/dashboard/bindings/dashboard_binding.dart';
import 'package:getx_template/app/modules/dashboard/views/dashboard_view.dart';
import 'package:getx_template/app/modules/settings/bindings/settings_binding.dart';
import 'package:getx_template/app/modules/settings/views/settings_view.dart';
import 'package:getx_template/app/modules/splash/bindings/splash_binding.dart';
import 'package:getx_template/app/modules/splash/views/splash_view.dart';
import 'package:getx_template/app/modules/task_details/bindings/task_details_binding.dart';
import 'package:getx_template/app/modules/task_details/views/task_details_view.dart';

import 'app_routes.dart';

abstract class AppPages {
  static final routes = [
    GetPage(
      name: AppRoutes.splash,
      page: () => const SplashView(),
      binding: SplashBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.dashboard,
      page: () => const DashboardView(),
      binding: DashboardBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.settings,
      page: () => const SettingsView(),
      binding: SettingsBinding(),
      transition: Transition.fadeIn,
    ),
    GetPage(
      name: AppRoutes.taskDetails,
      page: () => const TaskDetailsView(),
      binding: TaskDetailsBinding(),
      transition: Transition.rightToLeft,
    ),
  ];
}
