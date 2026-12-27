import 'package:get/get.dart';
import 'package:getx_template/app/data/repository/task_repository.dart';
import 'package:getx_template/app/modules/task/controllers/task_controller.dart';

class TaskBinding extends Bindings {
  @override
  void dependencies() {
    Get.lazyPut<TaskRepository>(() => TaskRepository());
    Get.lazyPut<TaskController>(() => TaskController());
  }
}
