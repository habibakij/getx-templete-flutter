import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_template/app/core/extension/app_extension.dart';
import 'package:getx_template/app/core/widget/central_app_bar.dart';
import 'package:getx_template/app/core/widget/empty_state_view.dart';
import 'package:getx_template/app/data/model/remote/response_model/post_model.dart';
import 'package:getx_template/app/modules/task_details/controllers/task_details_controller.dart';
import 'package:getx_template/l10n/app_localizations.dart';

class TaskDetailsView extends GetView<TaskDetailsController> {
  const TaskDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    final post = controller.post;
    return Scaffold(
      backgroundColor: context.colorScheme.surfaceContainerLow,
      appBar: CentralAppBar(
        titleText: l10n?.taskDetails ?? '',
        backgroundColor: context.colorScheme.surfaceContainerLow,
      ),
      body: post == null
          ? EmptyStateView(
              icon: Icons.search_off_rounded,
              title: l10n?.taskNotFoundTitle ?? '',
              message: l10n?.taskNotFoundDesc ?? '',
            )
          : _buildDetails(context, l10n, post),
    );
  }

  Widget _buildDetails(BuildContext context, AppLocalizations? l10n, PostModel post) {
    final scheme = context.colorScheme;
    final textTheme = Theme.of(context).textTheme;
    return SingleChildScrollView(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      child: Card(
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(20),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  Chip(
                    avatar: Icon(Icons.tag_rounded, size: 18, color: scheme.onPrimaryContainer),
                    label: Text('${post.id ?? '-'}'),
                    backgroundColor: scheme.primaryContainer,
                    side: BorderSide.none,
                  ),
                  Chip(
                    avatar:
                        Icon(Icons.person_rounded, size: 18, color: scheme.onSecondaryContainer),
                    label: Text(l10n?.assignedToUser(post.userId ?? 0) ?? ''),
                    backgroundColor: scheme.secondaryContainer,
                    side: BorderSide.none,
                  ),
                ],
              ),
              const SizedBox(height: 16),
              Text(
                post.title ?? '',
                style: textTheme.titleLarge?.copyWith(fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 12),
              Divider(color: scheme.outlineVariant.withValues(alpha: 0.5)),
              const SizedBox(height: 12),
              Text(
                l10n?.description ?? '',
                style: textTheme.labelLarge?.copyWith(color: scheme.primary),
              ),
              const SizedBox(height: 8),
              Text(
                post.body ?? '',
                style: textTheme.bodyLarge?.copyWith(
                  color: scheme.onSurfaceVariant,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
