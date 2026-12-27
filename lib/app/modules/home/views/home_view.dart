import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:getx_template/app/core/extension/app_extension.dart';
import 'package:getx_template/app/core/widget/central_app_bar.dart';
import 'package:getx_template/app/core/widget/empty_state_view.dart';
import 'package:getx_template/app/modules/home/controllers/home_controller.dart';
import 'package:getx_template/l10n/app_localizations.dart';

class HomeView extends GetView<HomeController> {
  const HomeView({super.key});

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context);
    return Scaffold(
      backgroundColor: context.colorScheme.surfaceContainerLow,
      appBar: CentralAppBar(
        titleText: l10n?.home ?? '',
        backgroundColor: context.colorScheme.surfaceContainerLow,
      ),
      body: EmptyStateView(
        icon: Icons.home_rounded,
        title: l10n?.homeEmptyTitle ?? '',
        message: l10n?.homeEmptyDesc ?? '',
      ),
    );
  }
}
