import 'package:get/get.dart';
import 'package:getx_template/app/modules/task_details/controllers/task_details_controller.dart';

class TaskDetailsBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TaskDetailsController>(() => TaskDetailsController());
  }
}
