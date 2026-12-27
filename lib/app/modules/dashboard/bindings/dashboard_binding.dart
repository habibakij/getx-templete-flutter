import 'package:get/get.dart';
import 'package:getx_template/app/modules/dashboard/controllers/dashboard_controller.dart';
import 'package:getx_template/app/modules/home/bindings/home_binding.dart';
import 'package:getx_template/app/modules/profile/bindings/profile_binding.dart';
import 'package:getx_template/app/modules/settings/bindings/settings_binding.dart';
import 'package:getx_template/app/modules/task/bindings/task_binding.dart';

class DashboardBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<DashboardController>(() => DashboardController());

    /// Tabs live inside the dashboard, so their bindings are registered here.
    HomeBinding().dependencies();
    TaskBinding().dependencies();
    ProfileBinding().dependencies();
    SettingsBinding().dependencies();
  }
}
