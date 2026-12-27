import 'package:get/get.dart';
import 'package:getx_template/app/core/constants/app_constants.dart';
import 'package:getx_template/app/data/model/remote/response_model/post_model.dart';
import 'package:getx_template/app/data/repository/task_repository.dart';
import 'package:getx_template/app/routes/app_routes.dart';

class TaskController extends GetxController {
  final TaskRepository _repository = Get.find<TaskRepository>();

  final posts = <PostModel>[].obs;
  final isLoading = false.obs;
  final isLoadingMore = false.obs;
  final hasError = false.obs;
  final hasLoadMoreError = false.obs;
  final hasMore = true.obs;
  int _page = 0;

  @override
  void onInit() {
    super.onInit();
    fetchPosts();
  }

  /// Loads the first page and replaces the list (initial load & pull-to-refresh).
  Future<void> fetchPosts() async {
    if (isLoading.value || isLoadingMore.value) return;
    isLoading.value = true;
    hasError.value = false;
    hasLoadMoreError.value = false;
    try {
      final result = await _repository.getPosts(page: 1);
      if (result == null) {
        hasError.value = true;
        return;
      }
      _page = 1;
      posts.assignAll(result);
      hasMore.value = result.length >= AppConstants.postPageSize;
    } catch (_) {
      // Network errors are already surfaced to the user by the Dio interceptors.
      hasError.value = true;
    } finally {
      isLoading.value = false;
    }
  }

  /// Appends the next page. Stops after a failure until [retryLoadMore] is called.
  Future<void> loadMore() async {
    if (isLoading.value || isLoadingMore.value || !hasMore.value || hasLoadMoreError.value) {
      return;
    }
    isLoadingMore.value = true;
    try {
      final result = await _repository.getPosts(page: _page + 1);
      if (result == null) {
        hasLoadMoreError.value = true;
        return;
      }
      _page++;
      posts.addAll(result);
      hasMore.value = result.length >= AppConstants.postPageSize;
    } catch (_) {
      hasLoadMoreError.value = true;
    } finally {
      isLoadingMore.value = false;
    }
  }

  void retryLoadMore() {
    hasLoadMoreError.value = false;
    loadMore();
  }

  void openDetails(PostModel post) => Get.toNamed(AppRoutes.taskDetails, arguments: post);
}
