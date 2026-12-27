import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_template/app/core/extension/app_extension.dart';
import 'package:getx_template/app/core/widget/central_app_bar.dart';
import 'package:getx_template/app/core/widget/empty_state_view.dart';
import 'package:getx_template/app/modules/task/controllers/task_controller.dart';
import 'package:getx_template/app/modules/task/views/widgets/load_more_footer.dart';
import 'package:getx_template/app/modules/task/views/widgets/post_tile.dart';
import 'package:getx_template/l10n/app_localizations.dart';

class TaskView extends GetView<TaskController> {
  const TaskView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colorScheme.surfaceContainerLow,
      appBar: CentralAppBar(
        titleText: l10n?.myTasks ?? '',
        backgroundColor: context.colorScheme.surfaceContainerLow,
      ),
      body: Obx(() {
        if (controller.isLoading.value && controller.posts.isEmpty) {
          return const Center(child: CircularProgressIndicator());
        }
        if (controller.hasError.value && controller.posts.isEmpty) {
          return EmptyStateView(
            icon: Icons.cloud_off_rounded,
            title: l10n?.taskLoadErrorTitle ?? '',
            message: l10n?.taskLoadErrorDesc ?? '',
            action: FilledButton.icon(
              onPressed: controller.fetchPosts,
              icon: const Icon(Icons.refresh_rounded),
              label: Text(l10n?.retry ?? ''),
            ),
          );
        }
        final showFooter = controller.hasMore.value || controller.hasLoadMoreError.value;
        return RefreshIndicator(
          onRefresh: controller.fetchPosts,
          child: controller.posts.isEmpty
              ? EmptyStateView(
                  icon: Icons.task_alt_rounded,
                  title: l10n?.taskEmptyTitle ?? '',
                  message: l10n?.taskEmptyDesc ?? '',
                )
              : ListView.separated(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                  itemCount: controller.posts.length + (showFooter ? 1 : 0),
                  separatorBuilder: (_, __) => const SizedBox(height: 12),
                  itemBuilder: (_, index) {
                    if (index == controller.posts.length) {
                      // Footer is built once the user nears the end: fetch the next page.
                      WidgetsBinding.instance.addPostFrameCallback((_) => controller.loadMore());
                      return LoadMoreFooter(
                        hasError: controller.hasLoadMoreError.value,
                        retryLabel: l10n?.retry ?? '',
                        onRetry: controller.retryLoadMore,
                      );
                    }
                    final post = controller.posts[index];
                    return PostTile(post: post, onTap: () => controller.openDetails(post));
                  },
                ),
        );
      }),
    );
  }
}
