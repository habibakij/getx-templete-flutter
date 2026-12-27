import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_template/app/core/extension/app_extension.dart';
import 'package:getx_template/app/core/widget/central_app_bar.dart';
import 'package:getx_template/app/core/widget/empty_state_view.dart';
import 'package:getx_template/app/modules/profile/controllers/profile_controller.dart';
import 'package:getx_template/l10n/app_localizations.dart';

class ProfileView extends GetView<ProfileController> {
  const ProfileView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colorScheme.surfaceContainerLow,
      appBar: CentralAppBar(
        titleText: l10n?.myProfile ?? '',
        backgroundColor: context.colorScheme.surfaceContainerLow,
      ),
      body: EmptyStateView(
        icon: Icons.person_rounded,
        title: l10n?.profileEmptyTitle ?? '',
        message: l10n?.profileEmptyDesc ?? '',
      ),
    );
  }
}
