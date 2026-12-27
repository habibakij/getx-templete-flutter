import 'package:get/get.dart';
import 'package:getx_template/app/data/model/remote/response_model/post_model.dart';

class TaskDetailsController extends GetxController {
  /// Passed from the task list via `Get.toNamed(..., arguments: post)`.
  late final PostModel? post;

  @override
  void onInit() {
    super.onInit();
    final args = Get.arguments;
    post = args is PostModel ? args : null;
  }
}
